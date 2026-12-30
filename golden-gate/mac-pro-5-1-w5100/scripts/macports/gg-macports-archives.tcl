# Golden Gate: lets MacPorts on Intel use ready-made packages from the newest macOS that has them.
# MacPorts asks for packages of the running macOS. When the official server has none for Intel, this service finds
# the same port, version and variants built for an older macOS and redirects MacPorts to it.
# Listens on this computer only, redirects to the official server only, never touches the content: MacPorts itself
# verifies every signature with its own key. A package built for the running macOS always comes first.
# Usage: tclsh gg-macports-archives.tcl TCP_PORT [server] [how many macOS versions back]
lassign $argv tcp server back
if {$server eq ""} {set server https://packages.macports.org}
if {$back eq ""} {set back 3}
set macports /opt/local/bin/port
proc say {t} { puts "[clock format [clock seconds] -format {%Y-%m-%d %H:%M:%S}] $t"; flush stdout }
set here [file dirname [file dirname [file normalize [info nameofexecutable]]]]
if {[catch {load [lindex [glob $here/lib/pextlib1.0/Pextlib.{dylib,so}] 0]} e]} { say "STOPPED: MacPorts library not usable: $e"; exit 1 }
proc ui_debug args {}; proc ui_info args {}; proc ui_warn args {}
array set known {}
# 1 = exists, 0 = the server says no, error = the server could not be asked
proc exists {path} {
    global server
    if {![catch {curl getsize $server$path} n]} { return [expr {$n > 0}] }
    if {[string match *404* $n]} { return 0 }
    error $n
}
proc find {path} {
    global known back
    if {![regexp {^(/[^/]+/[^/]+\.darwin_)(\d+)(\.x86_64\.[a-z0-9]+?)(\.sig|\.rmd160)?$} $path -> a n b sig]} { return $path }
    set key $a$n$b; set now [clock seconds]
    if {[info exists known($key)] && [lindex $known($key) 0] > $now} { set g [lindex $known($key) 1]
    } else {
        set g ""
        for {set v $n} {$v >= $n - $back} {incr v -1} { if {[exists $a$v$b]} { set g $a$v$b; break } }
        set known($key) [list [expr {$now + 600}] $g]
        if {$g eq ""} { say "MISSING [file tail $key]: MacPorts builds it from source" } else { say "FOUND [file tail $g]" }
    }
    if {$g eq ""} { return "" }
    return $g$sig
}
proc answer {c} {
    global server request
    if {[catch {gets $c l} n] || ($n < 0 && [eof $c])} { catch {close $c}; unset -nocomplain request($c); return }
    if {$n < 0} { if {[chan pending input $c] > 8192} { catch {close $c}; unset -nocomplain request($c) }; return }
    if {![info exists request($c)]} { set request($c) $l; return }
    if {[string trim $l] ne ""} return
    set l $request($c); unset request($c); set r "HTTP/1.1 404 Not Found\r\n"
    if {[regexp {^(?:GET|HEAD) (/[A-Za-z0-9._+%~@,=/-]*) HTTP/} $l -> path] && [string first .. $path] < 0} {
        if {$path eq "/gg-macports-archives"} { set r "HTTP/1.1 200 OK\r\nX-Service: gg-macports-archives\r\n"
        } else {
            if {[catch {find $path} g]} { say "SERVER NOT REACHED for [file tail $path]: $g"; set g $path }
            if {$g ne ""} { set r "HTTP/1.1 302 Found\r\nLocation: $server$g\r\n" }
        }
    }
    catch {puts -nonewline $c "${r}Content-Length: 0\r\nConnection: close\r\n\r\n"; flush $c}
    catch {close $c}
}
proc accept {c addr p} { fconfigure $c -blocking 0 -translation {auto binary}; fileevent $c readable [list answer $c] }
# MacPorts removed: leave with code 0, so launchd does not start the service again. Two checks, because selfupdate replaces the file.
proc watch {missed} {
    global macports every
    if {[file exists $macports]} { set missed 0 } elseif {[incr missed] > 1} { say "STOPPED: MacPorts was removed"; exit 0 }
    after $every [list watch $missed]
}
set every 30000; if {[info exists env(GG_WATCH_MS)]} { set every $env(GG_WATCH_MS) }
if {[catch {socket -server accept -myaddr 127.0.0.1 $tcp} e]} { say "STOPPED: cannot listen on 127.0.0.1:$tcp ($e)"; exit 1 }
say "STARTED 127.0.0.1:$tcp, source $server"
watch 0
vwait forever
