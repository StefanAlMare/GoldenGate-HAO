require 'etc'
require 'open3'
require 'digest'
require 'rexml/document'
require 'json'
require 'tmpdir'
STDOUT.sync = true
module GoldenABI
  PROFILES = %w[foundation-calendar skylight-button skylight-modifier].freeze
  UPDATE = '/Library/Application Support/hao/definitions'
  RUBY_BIN = '/usr/bin/ruby'
  def self.capture(*args)
    txt, good = Open3.capture2e(*args)
    raise 'external_command_failed' unless good.success?
    txt
  end
  # The volume-group UUID is the per-trial destination supplied by the
  # launcher. The generic data transaction has no host or disk identity.
  UUID=/\A[0-9A-F]{8}(?:-[0-9A-F]{4}){3}-[0-9A-F]{12}\z/i
  def self.read_plist(*args)
    raw=capture('/usr/sbin/diskutil',*args)
    doc=REXML::Document.new(raw)
    decode=lambda do |node|
      case node.name
      when 'dict'
        pairs=node.elements.to_a.each_slice(2)
        pairs.map{|key,value|[key.text.to_s,decode.call(value)]}.to_h
      when 'array' then node.elements.to_a.map{|n|decode.call(n)}
      when 'true' then true
      when 'false' then false
      else node.text.to_s
      end
    end
    decode.call(doc.root.elements[1])
  end
  def self.target!(mode,approved_group)
    raise 'expected_volume_group_invalid' unless UUID.match?(approved_group)
    root=read_plist('info','-plist','/')
    raise 'not_booted_root' unless root['MountPoint']=='/'
    group=root['APFSVolumeGroupID'] || root['APFSVolumeGroupUUID']
    label=root['VolumeName'].to_s
    if !group || !UUID.match?(group)
      # Some diskutil versions omit the group on the snapshot device.
      device=root['APFSVolumeDisk'] || root['APFSVolumeDiskIdentifier']
      device=root.fetch('DeviceIdentifier','').sub(/(disk\d+s\d+)s\d+\z/,'\1') if device.to_s.empty?
      containers=read_plist('apfs','list','-plist').fetch('Containers',[])
      member=containers.flat_map{|c|c.fetch('Volumes',[])}.find{|v|v['DeviceIdentifier']==device}
      group=member && member['APFSVolumeGroupID']
    end
    raise 'wrong_E_volume_group' unless group && group.casecmp(approved_group)==0
    build=capture('/usr/sbin/sysctl','-n','kern.osversion').strip
    model=capture('/usr/sbin/sysctl','-n','hw.model').strip
    boot=capture('/usr/sbin/sysctl','-n','kern.bootsessionuuid').strip
    snapshot=(root['APFSSnapshotUUID'] || root['SnapshotUUID']).to_s
    if !UUID.match?(snapshot) && mode!='--rollback'
      snapshots=read_plist('apfs','listSnapshots','/','-plist').fetch('Snapshots',[])
      mounted=snapshots.select do |x|
        x['SnapshotMountPoint']=='/' || x['MountPoint']=='/' ||
          (!root['APFSSnapshotName'].to_s.empty? && x['SnapshotName']==root['APFSSnapshotName']) ||
          (root['APFSSnapshot']==true && x['SnapshotUUID']==root['VolumeUUID'])
      end
      snapshot=mounted.first['SnapshotUUID'].to_s if mounted.size==1
    end
    raise 'active_snapshot_unknown' unless mode=='--rollback' || UUID.match?(snapshot)
    raise 'unsupported_data_format_build' unless build=='26B131' || mode=='--rollback'
    raise 'runtime_missing' unless mode=='--rollback' || File.executable?('/usr/libexec/hao')
    ingress='/usr/lib/hao/libGGMetalABIIngress.dylib'
    witness=File.file?(ingress) ? Digest::SHA256.file(ingress).hexdigest : 'absent'
    puts "GG_E_TARGET volume=#{label.gsub(/[^A-Za-z0-9._ -]/, '_')} group=#{group} snapshot=#{snapshot} model=#{model} build=#{build} boot=#{boot} ingress=#{witness}"
    [group.upcase,boot.upcase,snapshot.upcase]
  end
  class Run
    def initialize(dir,user,mode,group,identity)
      @dir,@user,@mode,@group,@identity=dir,user,mode,group,identity
      raise 'user_account_required' unless @user.uid>0
      raise 'restored_console_session_required' unless @mode=='--rollback' || @user.uid==File.stat('/dev/console').uid
    end
    def command(tool,*args)
      output,ok=Open3.capture2e(RUBY_BIN,'--disable-gems',File.join(@dir,tool),*args)
      puts output
      raise "#{tool}_failed" unless ok.success?
      output
    end
    def txn(*args)
      command('transaction.rb',*args)
    end
    def probe(mode,path=nil)
      cmd=[RUBY_BIN,'--disable-gems',File.join(@dir,'probe.rb'),File.join(@dir,'assets'),mode]
      cmd<<path if path
      if Process.euid==0
        cmd=['/usr/bin/sudo','-n','-H','-u',"##{@user.uid}",'--',*cmd]
      end
      text,status=Open3.capture2e({'HOME'=>@user.dir,'USER'=>@user.name,'LOGNAME'=>@user.name,'PATH'=>'/usr/bin:/bin:/usr/sbin:/sbin','LC_ALL'=>'C'},*cmd)
      puts text
      raise 'measurement_aborted' if status.signaled?
      rows=text.scan(/^GG_EFFECT (\S+) (broken|healthy|verified|unknown)\s*$/)
      raise 'incomplete_probe' unless rows.map(&:first).sort==PROFILES.sort
      rows.to_h
    end
    def inventory
      txt=txn('inventory')
      id=txt[/^GG_HAO_INVENTORY ([0-9a-f]{64})$/,1]
      states=txt.scan(/^GG_HAO_STATE (\S+) (\S+)$/).to_h
      raise 'incomplete_inventory' unless id && (PROFILES-states.keys).empty?
      [id,states]
    end
    def transaction_result(text,mode)
      m=text.match(/^GG_HAO_RESULT #{mode} ([1-9]\d*) ([0-9a-f]{64}) (\d+)$/)
      raise 'incomplete_transaction_receipt' unless m
      [m[1],m[2],text.scan(/^GG_HAO_SCOPE (\S+) \d+$/).flatten]
    end
    def run
      if @mode=='--rollback'
        txn('rollback')
        return
      end
      txn('recover') if @mode=='--apply'
      if @mode=='--verify'
        verified_receipt=txn('verify')
        raise 'package_has_pending_or_legacy_state' unless verified_receipt.match?(/^GG_HAO_RECEIPT phase=confirmed$/)
        version,_,scopes=transaction_result(verified_receipt,'verify')
        raise 'unsupported_validation_scope' unless (scopes-PROFILES).empty? && !scopes.empty?
        post=probe('post',File.join(UPDATE,"26B131-#{version}.haodefs"))
        raise 'existing_package_not_verified' unless scopes.all?{|p|post[p]=='verified'}
        outside=PROFILES-scopes
        tag=outside.empty? ? 'GG_E_ABI_PASS' : 'GG_E_ABI_PARTIAL'
        puts "#{tag} verified=#{scopes.join(',')} outside_managed_package=#{outside.join(',')} scope=translated_calls"
        return
      end
      sig,states=inventory
      pre=probe('pre')
      planned=PROFILES.select{|p|states[p]=='missing' && pre[p]=='broken'}
      PROFILES.each{|p| puts "GG_E_DECISION profile=#{p} state=#{states[p]} effect=#{pre[p]} selected=#{planned.include?(p) ? 1 : 0}"}
      if planned.empty?
        raise 'unresolved_contracts_nothing_applied' unless PROFILES.all?{|p|pre[p]=='healthy'}
        puts 'GG_E_ABI_NO_CHANGE all_three_controls_healthy'
        return
      end
      version,hash,scopes=transaction_result(txn('plan',sig,*planned),'plan')
      raise 'scope_mismatch' unless scopes==planned
      puts "GG_E_PLAN version=#{version} sha256=#{hash} profiles=#{planned.join(',')}"
      return if @mode=='--plan'
      # Target the exact version and immutable digest. An interrupted apply may
      # have published but not returned; recover consults its durable pending mark.
      raise 'target_changed_since_preflight' unless GoldenABI.target!(@mode,@group)==@identity
      committed=false
      owned_publication=false
      begin
        v,h,actual=transaction_result(txn('apply',sig,*planned),'installed')
        raise 'publication_mismatch' unless [v,h,actual]==[version,hash,planned]
        owned_publication=true
        post=probe('post',File.join(UPDATE,"26B131-#{version}.haodefs"))
        raise 'functional_or_placement_test_failed' unless planned.all?{|p|post[p]=='verified'}
        if pre.value?('healthy')
          after=probe('pre')
          raise 'previously_healthy_control_regressed' unless PROFILES.all?{|p|pre[p]!='healthy' || after[p]=='healthy'}
        end
        confirmed=txn('confirm',"#{version}:#{hash}")
        expected_line="GG_HAO_CONFIRMED version=#{version} sha256=#{hash}"
        raise 'confirmation_witness_missing' unless confirmed.lines.map(&:chomp).include?(expected_line)
        committed=true
      ensure
        txn('undo',"#{version}:#{hash}") if owned_publication && !committed
      end
      unresolved=PROFILES.reject{|p|planned.include?(p) || pre[p]=='healthy'}
      tag=unresolved.empty? ? 'GG_E_ABI_PASS' : 'GG_E_ABI_PARTIAL'
      puts "#{tag} confirmed=#{planned.join(',')} unresolved=#{unresolved.join(',')} version=#{version} scope=translated_calls" 
    end
  end
end
if $PROGRAM_NAME==__FILE__
  begin
    mode=ARGV.fetch(0)
    raise 'unsupported_mode' unless %w[--plan --apply --verify --rollback].include?(mode)
    group=ARGV.fetch(1)
    identity=GoldenABI.target!(mode,group)
    supplied=ARGV[2]
    raise 'target_changed_during_elevation' if supplied && identity.join(':')!=supplied
    uid=Process.euid==0 ? Integer(ENV.fetch('SUDO_UID')) : Process.euid
    raise 'use_owner_console_account' unless uid>0
    runner=GoldenABI::Run.new(File.dirname(__FILE__),Etc.getpwuid(uid),mode,group,identity)
    raise 'administrator_required' if %w[--apply --rollback].include?(mode) && Process.euid!=0
    # Stable system Library directory. A read-only directory descriptor
    # serializes entire cooperating sessions without adding a file to macOS.
    File.open('/Library','r') do |lock|
      raise 'another_HAO_repair_is_running' unless lock.flock(File::LOCK_EX|File::LOCK_NB)
      runner.run
    end
  rescue StandardError, Interrupt => e
    message=e.message.to_s.match?(/\A[A-Za-z0-9_.-]+\z/) ? e.message : e.class.name
    warn "GG_E_ABI_INCOMPLETE reason=#{message}"
    exit 2
  end
end
