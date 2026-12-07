require 'base64'
require 'digest'
require 'fileutils'
require 'json'
require 'stringio'
require 'tmpdir'
require 'zlib'
STDOUT.sync = true
self_code,mode,encoded_payload,expected,group,stamp=ARGV.shift(6)
ARGV.clear
begin
  raise 'modo necunoscut' unless %w[--self-test --plan --verify --apply --rollback].include?(mode)
  compressed=Base64.strict_decode64(encoded_payload)
  raise 'arhivă deteriorată' unless Digest::SHA256.hexdigest(compressed)==expected
  files=JSON.parse(Zlib::GzipReader.new(StringIO.new(compressed)).read)
  Dir.mktmpdir('gg-e-hao-', '/private/tmp') do |dir|
    files.each do |name,value|
      raise 'cale de intrare invalidă' unless name.match?(%r{\A(?:[\w-]+/)*[\w.-]+\z}) && !name.split('/').any?{|n|n=='.' || n=='..'}
      dest=File.join(dir,name)
      FileUtils.mkdir_p(File.dirname(dest),mode:0755)
      data=Base64.strict_decode64(value)
      File.open(dest,File::WRONLY|File::CREAT|File::EXCL,0600){|f|f.write(data)}
      File.chmod(name.start_with?('assets/') ? 0555 : 0444,dest)
    end
    # The bundle contains only public executable fixtures and sources. The
    # actual login user must be able to run the witnesses from the root stage.
    Dir.glob(File.join(dir,'**','*')).select{|p|File.directory?(p)}.each{|p|File.chmod(0755,p)}
    File.chmod(0755,dir)
    if mode=='--self-test'
      files.keys.grep(/\.rb\z/).each do |p|
        raise 'sintaxă Ruby invalidă' unless system('/usr/bin/ruby','--disable-gems','-c',File.join(dir,p),out:File::NULL)
      end
      files.keys.grep(%r{\Aassets/}).each do |p|
        raise 'semnătură invalidă' unless system('/usr/bin/codesign','--verify','--strict',File.join(dir,p))
      end
      puts "GG_E_HAO_SELFTEST files=#{files.size} signatures=6 package_sha256=#{expected}"
      next
    end
    require File.join(dir,'controller.rb')
    if %w[--apply --rollback].include?(mode) && Process.euid!=0
      identity=GoldenABI.target!(mode,group)
      raise 'contul sesiunii grafice diferă' unless mode=='--rollback' || File.stat('/dev/console').uid==Process.uid
      puts 'Pentru actualizarea datelor HAO urmează parola de administrator a MacBook-ului.'
      # The root process rereads and verifies the immutable bytes in argv and
      # reconstructs its own private working directory. It does not evaluate
      # files from the user-owned preflight directory.
      invoked=system('/usr/bin/sudo','--','/usr/bin/ruby','--disable-gems','-e',
        'eval(ARGV.shift.unpack1(%q{m0}))',self_code,self_code,mode,encoded_payload,expected,group,identity.join(':'))
    else
      invoked=system('/usr/bin/ruby','--disable-gems',File.join(dir,'controller.rb'),mode,group,*[stamp].compact)
    end
    exit($?.exitstatus || 2) unless invoked
  end
rescue StandardError, SystemCallError => e
  warn "GG_E_BOOTSTRAP_ERROR #{e.message}"
  exit 2
end
