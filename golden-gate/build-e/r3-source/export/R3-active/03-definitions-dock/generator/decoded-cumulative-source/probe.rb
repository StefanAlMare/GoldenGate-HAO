# frozen_string_literal: true

require 'tmpdir'
require_relative 'installer/compose-runtime'

module GGEffect
  extend self
  HAO = '/usr/libexec/hao'
  UPDATE = '/Library/Application Support/hao/definitions'
  CONTRACTS = {'foundation-calendar' => 'calendar', 'skylight-button' => 'dock-button',
               'skylight-modifier' => 'window-option'}.freeze
  SYSTEM_IMAGE = {'foundation-calendar' => '/System/Library/Frameworks/Foundation.framework/Versions/C/Foundation',
                  'skylight-button' => '/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/SkyLight',
                  'skylight-modifier' => '/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/SkyLight'}.freeze
  LIMIT = 8 * 1024 * 1024

  def read_log(path)
    return '' unless File.exist?(path)
    s = File.lstat(path)
    raise 'log_size_or_type' unless s.file? && s.size <= LIMIT
    File.binread(path).force_encoding('UTF-8').scrub
  end

  def kill_group(pid, signal)
    Process.kill(signal, -pid)
  rescue Errno::EPERM
    # Darwin may return EPERM for a group whose last live member has exited.
    begin
      Process.kill(signal, pid)
    rescue Errno::ESRCH
      nil
    end
  rescue Errno::ESRCH
    nil
  end

  def run(tmp, name, args, translated = false, budget = 24)
    Dir.mkdir(File.join(tmp, name), 0700)
    folder = File.join(tmp, name)
    env = {'PATH' => '/usr/bin:/bin:/usr/sbin:/sbin', 'HOME' => ENV.fetch('HOME'),
           'LC_ALL' => 'C', 'TMPDIR' => tmp}
    env['HAO_DIAG_DIR'] = folder if translated
    out = File.join(folder, 'stdout')
    err = File.join(folder, 'stderr')
    pid = Process.spawn(env, *args, unsetenv_others: true, pgroup: true, in: '/dev/null',
                        out: out, err: err, rlimit_fsize: [LIMIT, LIMIT])
    status = nil
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + budget
    begin
      until (result = Process.waitpid2(pid, Process::WNOHANG))
        if Process.clock_gettime(Process::CLOCK_MONOTONIC) >= deadline
          kill_group(pid, 'TERM')
          sleep 0.1
          kill_group(pid, 'KILL')
          Process.waitpid(pid)
          return {pid: pid, rc: nil, out: '', log: ''}
        end
        sleep 0.04
      end
      status = result[1]
    ensure
      if $!
        kill_group(pid, 'KILL')
        begin; Process.waitpid(pid); rescue Errno::ECHILD; end
      end
    end
    logs = [err, File.join(folder, 'console.log'), File.join(folder, 'console.log.0')]
    {pid: pid, rc: status.exitstatus, out: read_log(out), log: logs.map { |p| read_log(p) }.join("\n")}
  end

  def measured(contract, arch, result)
    rc = result[:rc]
    lines = result[:out].lines.map(&:chomp).reject(&:empty?)
    return :unknown unless lines.size == 1
    line = lines.first
    case contract
    when 'foundation-calendar'
      return :healthy if rc == 0 && line == "GG_CALENDAR arch=#{arch} hour=0 date=present"
      return :broken if rc == 1 && line == "GG_CALENDAR arch=#{arch} hour=0 date=nil"
    when 'skylight-button'
      m = /\AGG_BUTTON arch=#{arch} released=(\d+) low_byte_pressed=(\d+) false_pressed=(\d+)\z/.match(line)
    when 'skylight-modifier'
      m = /\AGG_WINDOW_OPTION arch=#{arch} option=liber public=(\d+) octet_diferit=(\d+) numai_sus=(\d+)\z/.match(line)
    end
    if m
      observed, wrong, high = m.captures.map(&:to_i)
      return :unknown unless (4..6).include?(observed) && wrong == 0
      return :healthy if high == 0 && rc == 0
      return :broken if high == observed && rc == 1
    end
    :unknown
  end

  def package_evidence(path)
    name = /\A26B131-([1-9]\d{0,9})\.haodefs\z/.match(File.basename(path))
    raise 'bad_package_path' unless name && name[1].to_i <= 2147483647 && File.dirname(path) == UPDATE &&
      File.realpath(path) == path
    st = File.lstat(path)
    raise 'bad_package_metadata' unless st.file? && st.uid.zero? && st.gid.zero? && (st.mode & 022).zero? && st.size <= GGCompose::LIMIT
    raw = File.binread(path)
    header, hash, body = raw.split("\n",3)
    raise 'invalid_package' unless body && header == "hao-defs 1 build=26B131 version=#{name[1]}" &&
      hash == "sha256 #{Digest::SHA256.hexdigest(body)}"
    units = {}
    body.each_line do |line|
      fields = line.split('#',2)[0].to_s.split
      next unless fields[0] == 'ifunit'
      uuid = fields[1].to_s.downcase
      raise 'bad_unit_row' unless fields.length == 3 && !units.key?(uuid)
      units[uuid] = GGCompose.unit_read(uuid, Base64.strict_decode64(fields[2]))
    end
    [units, Digest::SHA256.hexdigest(raw)]
  end

  def thresholds(contract, contents)
    uuid = GGCompose::GROUPS.fetch(contract)[0]
    rows = contents.fetch(uuid, {})
    scopes = CONTRACTS.keys.select do |s|
      u, hash = GGCompose::GROUPS.fetch(s)
      next false unless u == uuid
      input = File.binread(File.join(__dir__, 'installer', 'units', "#{s}.ifunit"))
      raise 'recipe_changed' unless Digest::SHA256.hexdigest(input) == hash
      GGCompose.unit_read(uuid, input).all? { |symbol, abi| rows[symbol] == abi }
    end
    return nil unless scopes.include?(contract)
    # SkyLight has two aliases per operation, one implementation per alias pair.
    [rows.size, scopes.length]
  end

  def same_pid_messages(result)
    regex = /\Ahao\[[^\]\r\n:]+:#{Integer(result[:pid])}\]:\s*(.*?)\s*\z/
    result[:log].lines.map { |line| regex.match(line.chomp) }.compact.map { |m| m[1] }
  end

  def placement(contract, path, limits, messages)
    return false unless limits
    chosen = messages.grep(/\Adefinitions file .*: \d+ ifunit rows\z/).uniq
    return false unless chosen.size == 1 && chosen[0].match?(/\Adefinitions file #{Regexp.escape(path)}: [1-9]\d* ifunit rows\z/)
    uuid = GGCompose::GROUPS.fetch(contract)[0]
    unit = messages.select { |line| line.start_with?("interface unit #{uuid} ", "interface unit /usr/lib/hao/if/#{uuid} ") }.uniq
    return false unless unit.length == 1
    rx = /\Ainterface unit #{uuid} from the definitions file \(#{Regexp.escape(SYSTEM_IMAGE.fetch(contract))}\): (\d+) records, (\d+) at their addresses\z/
    m = rx.match(unit.first)
    m && m[1].to_i == limits[0] && (limits[1]..m[1].to_i).cover?(m[2].to_i)
  end

  def classify(contract, phase, native, translated, path, limits)
    return ['unknown', 'native_control'] unless measured(contract, 'x86_64', native) == :healthy
    result = measured(contract, 'arm64', translated)
    messages = same_pid_messages(translated)
    return ['unknown', 'translated_witness'] if result == :unknown
    return [result.to_s, 'native_translated'] if phase == 'pre'
    return ['unknown', 'translated_mismatch'] unless result == :healthy
    return ['unknown', 'definitions_placement'] unless placement(contract, path, limits, messages)
    ['verified', 'same_pid_package_unit_and_result']
  end

  def main(argv)
    assets, phase, expected = argv
    unless (phase == 'pre' && argv.size == 2) || (phase == 'post' && argv.size == 3)
      warn 'usage: ruby --disable-gems probe.rb ASSETS pre|post [PATH_TO_EXPECTED_PACKAGE]'; return 2
    end
    unknown = false
    Dir.mktmpdir('gg-effects-', '/private/tmp') do |tmp|
      common = nil
      begin
        raise 'uid' if Process.uid.zero?
        build = run(tmp, 'build', ['/usr/sbin/sysctl','-n','kern.osversion'])
        raise 'target_build' unless build[:rc] == 0 && build[:out].strip == '26B131'
        arch = run(tmp,'arch',['/usr/bin/uname','-m'])
        raise 'architecture' unless arch[:rc] == 0 && arch[:out].strip == 'x86_64'
        raise 'missing_runtime' unless File.executable?(HAO)
        units, package_hash = package_evidence(expected) if phase == 'post'
      rescue StandardError
        common = 'host_or_package_preflight'
      end
      CONTRACTS.each do |contract, binary|
        state, reason = 'unknown', common
        begin
          unless common
            pair = %w[x86_64 arm64].map { |a| File.join(File.realpath(assets), "#{binary}-#{a}") }
            raise 'missing_witness' unless pair.all? { |p| File.lstat(p).file? && File.executable?(p) }
            uuid_cmd = if contract == 'foundation-calendar'
                         ['/usr/bin/arch','-x86_64','/usr/bin/ruby','--disable-gems',File.realpath(__FILE__),'--foundation-image']
                       else
                         [pair.first,'--uuid']
                       end
            id = run(tmp,binary+'-uuid',uuid_cmd)
            raise 'wrong_image' unless id[:rc] == 0 && id[:out].lines.map(&:chomp) == [GGCompose::GROUPS.fetch(contract)[0]]
            limits = thresholds(contract, units) if phase == 'post'
            native = run(tmp,binary+'-native',[pair.first])
            arm = run(tmp,binary+'-translated',[HAO,'-v','--',pair.last],true)
            state, reason = classify(contract,phase,native,arm,expected,limits)
            if phase == 'post' && package_evidence(expected)[1] != package_hash
              state, reason = 'unknown', 'package_changed'
            end
          end
        rescue StandardError => e
          state, reason = 'unknown', %w[missing_witness wrong_image recipe_changed].include?(e.message) ? e.message : 'unavailable'
        end
        puts "GG_EFFECT_DETAIL #{contract} reason=#{reason} scope=standalone_abi"
        puts "GG_EFFECT #{contract} #{state}"
        unknown ||= state == 'unknown'
      end
    end
    unknown ? 2 : 0
  end
end

if __FILE__ == $PROGRAM_NAME
  if ARGV == ['--foundation-image']
    require 'fiddle'
    foundation = Fiddle.dlopen('/System/Library/Frameworks/Foundation.framework/Foundation')
    symbol = foundation['$s10Foundation14DateComponentsV8calendar8timeZone3era4year5month3day4hour6minute6second10nanosecond7weekday0O7Ordinal7quarter11weekOfMonth0rS4Year0h7ForWeeksU0AcA8CalendarVSg_AA04TimeF0VSgSiSgA13ZtcfC']
    dladdr = Fiddle::Function.new(Fiddle::Handle::DEFAULT['dladdr'],
      [Fiddle::TYPE_VOIDP, Fiddle::TYPE_VOIDP], Fiddle::TYPE_INT)
    info = Fiddle::Pointer.malloc(4 * Fiddle::SIZEOF_VOIDP)
    abort 'missing dyld image' if dladdr.call(symbol, info) == 0
    base = Fiddle::Pointer.new(info[Fiddle::SIZEOF_VOIDP, Fiddle::SIZEOF_VOIDP].unpack1('J'))
    magic, cpu, _, _, count, bytes = base[0, 32].unpack('L<8')
    abort 'invalid Intel header' unless magic == 0xfeedfacf && cpu == 0x01000007 && bytes < 4_194_304
    cursor = 32
    count.times do
      abort 'truncated load command' if cursor + 8 > 32 + bytes
      cmd, size = base[cursor, 8].unpack('L<2')
      abort 'invalid load command' if size < 8 || cursor + size > 32 + bytes
      if cmd == 0x1b && size == 24
        puts base[cursor + 8, 16].unpack1('H*')
        exit 0
      end
      cursor += size
    end
    abort 'missing LC_UUID'
  end
  exit GGEffect.main(ARGV)
end
