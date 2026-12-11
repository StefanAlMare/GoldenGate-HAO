"""Give one CLI build its own out-of-process Swift Build service on Golden Gate C."""
import hashlib
import json
import os
from pathlib import Path
import plistlib
import runpy
import shutil
import struct
import subprocess


XCODE = Path("/Applications/Xcode-27.2.app")
CLT = Path("/Library/Developer/CommandLineTools")
RUNNER = Path("/usr/libexec/hao")
SERVICE = Path("Contents/SharedFrameworks/SwiftBuild.framework/Versions/A/PlugIns/SWBBuildService.bundle")
NAME = "SWBBuildService"
OVERRIDES = ("SWBBUILDSERVICE_PATH", "XCBBUILDSERVICE_PATH")


def _plist(path):
    with path.open("rb") as stream:
        return plistlib.load(stream)


def _check_device():
    if os.uname().sysname != "Darwin" or os.uname().machine != "x86_64":
        raise RuntimeError("Proba este destinată MacBook-ului Intel.")
    if os.getuid() == 0 or os.getuid() != os.geteuid() or os.stat("/dev/console").st_uid != os.getuid():
        raise RuntimeError("Rulează proba din sesiunea utilizatorului MacBook-ului.")
    for args, expected in ((["/usr/sbin/sysctl", "-n", "hw.model"], "MacBookPro9,1"),
                           (["/usr/bin/sw_vers", "-buildVersion"], "26B131")):
        if subprocess.check_output(args, text=True, timeout=10).strip() != expected:
            raise RuntimeError("Proba cere MacBookPro9,1 cu Golden Gate C 26B131.")


def _validate_source(app, runner):
    if _plist(app / "Contents/version.plist").get("ProductBuildVersion") != "27B52":
        raise RuntimeError("Instalarea sursă nu corespunde buildului 27B52.")
    contents = app / SERVICE / "Contents"
    info = _plist(contents / "Info.plist")
    fields = ("CFBundleIdentifier", "CFBundleExecutable", "CFBundlePackageType", "CFBundleVersion")
    if tuple(info.get(key) for key in fields) != ("com.apple.dt.SWBBuildService", NAME, "BNDL", "25400.0.25"):
        raise RuntimeError("Identitatea serviciului Swift Build diferă de cea verificată pentru 27B52.")
    for path in (runner, contents / "MacOS" / NAME):
        if not path.is_file() or not os.access(path, os.X_OK):
            raise RuntimeError("Executabil indisponibil: " + str(path))
    for name in ("Frameworks", "PlugIns"):
        if not (contents / name).is_dir():
            raise RuntimeError("Director absent din serviciul instalat: " + str(contents / name))


def _link_siblings(original, private, omitted):
    for child in original.iterdir():
        if child.name not in omitted:
            # Preserve e.g. Versions/Current -> A: traversal through the alias
            # must reach our physical A, rather than return to the donor bundle.
            target = os.readlink(child) if child.is_symlink() else child
            if child.is_symlink() and not os.path.isabs(target) and ".." in Path(target).parts:
                target = child
            (private / child.name).symlink_to(target)


def _copy_executable(original, dest):
    shutil.copyfile(original, dest)
    with original.open("rb") as first, dest.open("rb") as second:
        if hashlib.file_digest(first, "sha256").digest() != hashlib.file_digest(second, "sha256").digest():
            raise RuntimeError("Copia executabilului diferă de sursă: " + str(dest))
    dest.chmod(0o700)


def _private_service(root, app, runner):
    _validate_source(app, runner)
    # Mach-O @executable_path climbs out of the service bundle. Create each
    # directory in that chain physically, with its original siblings available.
    original = app
    private = root / app.name
    private.mkdir(mode=0o700)
    for component in (*SERVICE.parts, "Contents", "MacOS"):
        _link_siblings(original, private, {component})
        original = original / component
        private = private / component
        private.mkdir(mode=0o700)
    # CoreFoundation can observe the native main executable before HAO presents
    # its guest identity. Give both sides the service's real bundle leaf name.
    # The original ARM guest runs directly from the source app, with its own
    # @loader_path and @executable_path relative to the unchanged installation.
    _link_siblings(original, private, {NAME})
    _copy_executable(runner, private / NAME)
    return private


# The SwiftBuild client inspects the Mach-O slices of its launch URL before
# spawning the service. A script with a shebang cannot be the override target.
LAUNCHER = r'''
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main(int argc, char **argv) {
    int mark = open(MARK_PATH, O_WRONLY | O_APPEND | O_NOFOLLOW | O_CLOEXEC);
    if (mark < 0) { perror("service marker"); return 126; }
    int written = dprintf(mark, "launcher pid=%ld ppid=%ld argc=%d\n",
                          (long)getpid(), (long)getppid(), argc);
    if (close(mark) != 0 || written < 0) { perror("service marker write"); return 126; }
    int err = open(STDERR_PATH, O_WRONLY | O_APPEND | O_NOFOLLOW);
    if (err < 0 || dup2(err, STDERR_FILENO) < 0) { perror("service stderr"); return 126; }
    if (err != STDERR_FILENO) close(err);
    // Keep stdin, stdout, other inherited IPC fds and all caller arguments.
    char **args = calloc((size_t)argc + 4, sizeof(*args));
    if (!args) { perror("service arguments"); return 126; }
    args[0] = RUNNER_PATH;
    args[1] = "-v";
    args[2] = "--";
    args[3] = GUEST_PATH;
    for (int i = 1; i < argc; ++i) args[3+i] = argv[i];
    if (unsetenv("HAO_EXEC") != 0) { perror("service environment"); return 126; }
    execv(RUNNER_PATH, args);
    perror("service exec");
    return 126;
}
'''


def _source_text(paths):
    # Encode filesystem bytes as C literals without shell or Unicode escaping.
    def c_literal(path):
        return '"' + "".join("\\%03o" % c for c in os.fsencode(path)) + '"'
    return "".join(f"#define {key} {c_literal(path)}\n" for key, path in paths.items()) + LAUNCHER


def _compile(source, launcher, log):
    env = dict(os.environ, DEVELOPER_DIR=str(CLT))
    for key in ("XCODE_DEVELOPER_DIR_PATH", "SDKROOT", "TOOLCHAINS", "HAO_EXEC", "ARCHFLAGS", "CC", "LD"):
        env.pop(key, None)
    args = [str(CLT / "usr/bin/clang"), "-arch", "x86_64", "-isysroot", str(CLT / "SDKs/MacOSX.sdk"),
            "-Os", str(source), "-o", str(launcher)]
    with log.open("xb", buffering=0) as stream:
        try:
            subprocess.run(args, env=env, cwd=source.parent, stdout=stream, stderr=subprocess.STDOUT,
                           timeout=240, check=True)
        except (OSError, subprocess.SubprocessError) as error:
            stream.write(f"CLT: {error}\nFolosesc compilatorul și linkerul din Xcode 27B52.\n".encode())
            _compile_with_xcode(source, launcher, stream, env)
    with launcher.open("rb") as stream:
        header = stream.read(16)
    if len(header) != 16:
        raise RuntimeError("Antetul Mach-O al lansatorului este incomplet.")
    magic, cpu, _, kind = struct.unpack("<4I", header)
    if (magic, cpu, kind) != (0xfeedfacf, 0x01000007, 2):
        raise RuntimeError("Lansatorul privat nu este un executabil Mach-O x86_64.")
    launcher.chmod(0o700)


def _compile_with_xcode(source, launcher, stream, env):
    support = runpy.run_path(str(Path(__file__).with_name("toolchain.py")))
    developer = XCODE / "Contents/Developer"
    tools = developer / "Toolchains/XcodeDefault.xctoolchain/usr/bin"
    sdk = (developer / "Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk").resolve(strict=True)
    settings = sdk / "SDKSettings.plist"
    info = _plist(settings) if settings.is_file() else json.loads((sdk / "SDKSettings.json").read_bytes())
    env = dict(env, DEVELOPER_DIR=str(developer), SDKROOT=str(sdk))
    obj = source.with_suffix(".o")
    cc = [*support["tool_command"](tools / "clang"), "-target", "x86_64-apple-macos15.0",
          "-Os", "-isysroot", str(sdk), "-fno-modules", "-c", str(source), "-o", str(obj)]
    ld = [*support["tool_command"](tools / "ld"), "-arch", "x86_64", "-platform_version", "macos",
          "15.0", str(info["Version"]), "-syslibroot", str(sdk), "-L" + str(sdk / "usr/lib"),
          "-o", str(launcher), str(obj), "-lSystem"]
    for args in (cc, ld):
        try:
            support["run_logged"](args, source.parent, env, stream, 300)
        except (OSError, RuntimeError, subprocess.SubprocessError) as error:
            raise RuntimeError("Construirea lansatorului a eșuat. Vezi Service-compile.log.") from error


def prepare(folder: Path) -> dict:
    """Create one diagnostic service. Pass the returned map to the client environment."""
    _check_device()
    folder = Path(folder).resolve(strict=True)
    if not folder.is_dir() or folder.stat().st_uid != os.getuid():
        raise RuntimeError("Directorul de diagnostic trebuie să aparțină utilizatorului.")
    root = folder / ".service-view"
    root.mkdir(mode=0o700)
    private = _private_service(root, XCODE, RUNNER)
    # An explicit executable override may have any leaf name. Keeping the
    # launcher here also makes the client's inferred bundle URL the real view.
    launcher = private / "GoldenGateServiceLaunch"
    if launcher.exists() or launcher.is_symlink():
        raise RuntimeError("Numele lansatorului privat este deja ocupat.")
    mark = folder / "Service-launch.log"
    err = folder / "Service-stderr.log"
    for path in (mark, err):
        with path.open("xb"):
            pass
        path.chmod(0o600)
    source = root / "service_launch.c"
    paths = {"MARK_PATH": mark, "STDERR_PATH": err, "RUNNER_PATH": private / NAME,
             "GUEST_PATH": XCODE / SERVICE / "Contents/MacOS" / NAME}
    source.write_text(_source_text(paths), encoding="ascii")
    _compile(source, launcher, folder / "Service-compile.log")
    return dict.fromkeys(OVERRIDES, str(launcher))
