# encoding: UTF-8
# Golden Gate — Data-only toolchain receiver, R2. Ruby from the running OS.
require 'json'
require 'digest'
require 'base64'
require 'etc'
require 'fileutils'
require 'tmpdir'
require 'open3'
require 'timeout'
STDOUT.sync = true
module GG
  DATA='/System/Volumes/Data'.freeze
  BUILD='26B131'.freeze
  REG='opt/local/var/macports/registry/registry.db'.freeze
  UUID=/\A[0-9A-F]{8}(?:-[0-9A-F]{4}){3}-[0-9A-F]{12}\z/i
  FLAGS=%w[--acls --xattrs --fflags --mac-metadata].freeze
  def self.need(ok,msg); raise RuntimeError,msg unless ok; end
  def self.capture(*cmd)
    s,st=Open3.capture2e(*cmd); need(st.success?,"Command failed (#{st.exitstatus}): #{cmd.first} #{cmd[1]}"); s
  end
  def self.run(*cmd)
    need(system(*cmd),"Command failed: #{cmd.first} #{cmd[1]}")
  end
  def self.plist(*args)
    require 'rexml/document'
    raw=capture('/usr/sbin/diskutil',*args)
    dec=lambda do |node|
      case node.name
      when 'dict' then node.elements.to_a.each_slice(2).map{|k,v| [k.text.to_s,dec.call(v)]}.to_h
      when 'array' then node.elements.to_a.map{|v|dec.call(v)}
      when 'true' then true
      when 'false' then false
      when 'integer' then Integer(node.text)
      else node.text.to_s
      end
    end
    dec.call(REXML::Document.new(raw).root.elements[1])
  end
  def self.group(info)
    g=info['APFSVolumeGroupID'] || info['APFSVolumeGroupUUID']
    return g.upcase if g && UUID.match?(g)
    dev=info['APFSVolumeDisk'] || info['APFSVolumeDiskIdentifier']
    dev=info.fetch('DeviceIdentifier','').sub(/(disk\d+s\d+)s\d+\z/,'\\1') if dev.to_s.empty?
    row=plist('apfs','list','-plist').fetch('Containers',[]).flat_map{|c|c.fetch('Volumes',[])}.find{|v|v['DeviceIdentifier']==dev}
    g=row && (row['APFSVolumeGroupID'] || row['APFSVolumeGroupUUID'])
    g.to_s.upcase
  end
  def self.target(expected,user,boot=nil)
    root=plist('info','-plist','/'); di=plist('info','-plist',DATA)
    g=group(di)
    need(UUID.match?(g) && group(root)==g && (expected.empty? || expected==g),'Grup APFS destinatie diferit.')
    need(root['MountPoint']=='/' && di['MountPoint']==DATA,'Montare destinatie diferita.')
    build=capture('/usr/sbin/sysctl','-n','kern.osversion').strip
    model=capture('/usr/sbin/sysctl','-n','hw.model').strip
    now=capture('/usr/sbin/sysctl','-n','kern.bootsessionuuid').strip.upcase
    need(build==BUILD && model=='MacBookPro9,1','Build/model diferit.')
    need(UUID.match?(now) && (boot.nil? || boot==now),'Sesiunea de pornire s-a schimbat.')
    u=Etc.getpwnam(user); need(u.uid>0 && u.dir=="/Users/#{user}",'Cont destinatie neasteptat.')
    {'group'=>g,'volume'=>root['VolumeName'].to_s,'build'=>build,'device'=>root['DeviceIdentifier'].to_s,'boot'=>now,'uid'=>u.uid,'gid'=>u.gid}
  end
  def self.lexist(p); File.exist?(p) || File.symlink?(p); end
  def self.relparts(rel)
    need(rel.is_a?(String) && !rel.empty? && !rel.start_with?('/') && !rel.match?(/[\r\n\x00]/),'Cale invalida.')
    parts=rel.split('/',-1); need(parts.none?{|x|['','.','..'].include?(x)},'Cale invalida: '+rel); parts
  end
  def self.contained(root,rel,final_link=false)
    q=root; parts=relparts(rel)
    parts.each_with_index do |part,i|
      q=File.join(q,part)
      need(!File.symlink?(q) || (final_link && i==parts.size-1),'Parinte simbolic: '+q)
    end
    q
  end
  def self.inroot(root,rel)
    todo=relparts(rel); done=[]; seen=0
    until todo.empty?
      part=todo.shift
      next if part=='' || part=='.'
      if part=='..'; need(!done.empty?,'Symlink in afara volumului.');done.pop;next;end
      q=File.join(root,*done,part)
      if File.symlink?(q)
        seen+=1;need(seen<=40,'Bucla symlink.');link=File.readlink(q)
        done=[] if link.start_with?('/')
        todo=link.split('/')+todo
      else
        done<<part
      end
    end
    File.join(root,*done)
  end
  def self.base_paths(user)
    ['opt/local','Applications/Xcode-27.2.app','Applications/Xcode.app','Library/Developer/CommandLineTools',"Users/#{user}/Developer/GoldenGateToolchain","Users/#{user}/Library/Application Support/GoldenGate/Xcode-Locations"]
  end
  def self.allowed(rel,user)
    relparts(rel)
    return true if base_paths(user).any?{|b|rel==b || rel.start_with?(b+'/')}
    return true if rel=='Applications/MacPorts' || rel.start_with?('Applications/MacPorts/')
    return true if %w[Library/Frameworks/ Library/LaunchDaemons/ Library/LaunchAgents/].any?{|p|rel.start_with?(p)}
    return true if rel=='Library/Preferences/com.apple.dt.Xcode.plist'
    return true if rel.start_with?("Users/#{user}/Library/Application Support/GoldenGate/Xcode")
    rel.start_with?("Users/#{user}/Library/LaunchAgents/") && File.basename(rel).downcase.include?('goldengate') && File.basename(rel).downcase.include?('xcode')
  rescue RuntimeError
    false
  end
  def self.validate(m,g,user)
    need(m['schema']==2 && m['target_group']==g && m['user']==user && m['source_group']!=g && UUID.match?(m['source_group'].to_s),'Manifest nepotrivit.')
    paths=m.fetch('paths'); need(paths.uniq==paths && (base_paths(user)-paths).empty?,'Manifest incomplet.')
    need(paths.all?{|r|allowed(r,user)},'Cale Data neautorizata.')
    need(paths.none?{|a|paths.any?{|b|a!=b && b.start_with?(a+'/')}},'Cai suprapuse.')
    need(paths.sort==m.fetch('trees').keys.sort,'Inventar incomplet.')
    critical=m.fetch('critical')
    need(critical.key?(REG) && critical.keys.all?{|k|relparts(k);paths.any?{|r|k==r || k.start_with?(r+'/')}},'Hash in afara inventarului sau registru lipsa.')
    ref=m.fetch('system_reference'); rpaths=ref.fetch('paths')
    need(rpaths.uniq==rpaths && rpaths.sort==ref.fetch('trees').keys.sort && rpaths.all?{|r|relparts(r);r.start_with?('usr/bin/','usr/lib/hao/') || r=='usr/libexec/hao'},'Cale referinta invalida.')
    need((ref.fetch('sha256').keys-rpaths).empty?,'Hash referinta invalid.')
    [m['trees'],ref['trees']].each{|ts|ts.each_value{|v|need(v['entries'].is_a?(Integer) && v['entries']>0 && v['bytes'].is_a?(Integer) && v['bytes']>=0 && /\A[0-9a-f]{64}\z/.match?(v['metadata'].to_s),'Inventar invalid.')}}
    [critical,ref['sha256']].each{|ts|ts.each_value{|v|need(/\A[0-9a-f]{64}\z/.match?(v.to_s),'Hash invalid.')}}
    need(m.fetch('ports').is_a?(Array) && !m['ports'].empty?,'Registru sursa lipsa.')
    true
  end
  def self.busy
    rows=capture('/bin/ps','-axo','pid=,comm=').lines
    bad=rows.select{|s|['/opt/local/','/Applications/Xcode','/Library/Developer/CommandLineTools/','/SWBBuildServiceBundle'].any?{|v|s.include?(v)}}
    need(bad.empty?,'Inchide procesele toolchain: '+bad.first(10).map(&:strip).join('; '))
  end
  def self.lookup;yield;rescue ArgumentError;nil;end
  def self.account(m,create=false)
    uid=Integer(m.fetch('uid'));gid=Integer(m.fetch('gid'));need(uid>0 && gid>0,'UID/GID MacPorts invalid.')
    g=lookup{Etc.getgrnam('macports')};u=lookup{Etc.getpwnam('macports')}
    need(g ? g.gid==gid : lookup{Etc.getgrgid(gid)}.nil?,'GID MacPorts conflict.')
    need(u ? u.uid==uid && u.gid==gid : lookup{Etc.getpwuid(uid)}.nil?,'UID MacPorts conflict.')
    return unless create
    unless g;run('/usr/bin/dscl','.','-create','/Groups/macports','PrimaryGroupID',gid.to_s);run('/usr/bin/dscl','.','-create','/Groups/macports','RealName','MacPorts');end
    unless u
      {'UniqueID'=>uid.to_s,'PrimaryGroupID'=>gid.to_s,'RealName'=>'MacPorts','UserShell'=>'/usr/bin/false','NFSHomeDirectory'=>'/opt/local/var/macports/home','Password'=>'*','IsHidden'=>'1'}.each{|k,v|run('/usr/bin/dscl','.','-create','/Users/macports',k,v)}
    end
    account(m,false);puts 'GG_MACPORTS_ACCOUNT_READY'
  end
  def self.makeparents(path,root,user)
    missing=[];p=path
    until File.exist?(p);need(!File.symlink?(p),'Parinte simbolic: '+p);missing<<p;p=File.dirname(p);end
    need(File.directory?(p) && !File.symlink?(p) && (p==root || p.start_with?(root+'/')),'Parinte invalid.')
    u=Etc.getpwnam(user)
    missing.reverse_each do |q|
      Dir.mkdir(q,0755)
      File.chown(u.uid,u.gid,q) if q.start_with?(root+"/Users/#{user}/")
    end
  end
  def self.write_new(path,bytes,mode=0600)
    File.open(path,File::WRONLY|File::CREAT|File::EXCL,mode){|f|f.write(bytes);f.flush;f.fsync}
  end
  def self.free_bytes(root)
    line=capture('/bin/df','-Pk',root).lines.last
    fields=line.to_s.split; need(fields.length>=6 && fields[3].match?(/\A\d+\z/),'Spatiul liber nu poate fi determinat.')
    Integer(fields[3])*1024
  end
  # Publish the one recorded R4 transaction after explicit owner acceptance
  # of prior offline inventory and hashes. Do not scan files again.
  # References remain inactive; no chflags or content validation is performed.
  TX='GoldenGate-Toolchain-E-stage-20261205-6620-1xr84o'.freeze
  EXPECTED='ab72d3a7559b95dfe4ac534fcf70caffed98c72679586aedc39536228ceb2af3'.freeze
  GROUP='6EE3990C-0000-0000-0000-000000000000'.freeze
  def self.secure_directory(p)
    s=File.lstat(p);need(s.directory? && !s.symlink? && s.uid==0 && (s.mode&077)==0,'Director nesigur: '+p);p
  end
  def self.secure_file(p,max=32*1024*1024)
    s=File.lstat(p);need(s.file? && !s.symlink? && s.uid==0 && (s.mode&077)==0 && s.size<=max,'Fisier tranzactie nesigur: '+p);File.binread(p)
  end
  def self.finalize(user)
    need(Process.euid==0,'Finalizarea necesita sudo pe MacBook.')
    need(user=='gg-user','Utilizator diferit de tranzactia autorizata.')
    ident=target(GROUP,user)
    puts 'GG_FINALIZE_TARGET '+JSON.generate(ident)
    tx=secure_directory(contained(DATA,'private/var/db/GoldenGate-Toolchain-Migration/'+TX))
    raw=secure_file(contained(tx,'manifest.json'))
    need(Digest::SHA256.hexdigest(raw)==EXPECTED,'Manifestul nu coincide cu tranzactia confirmata de proprietar.')
    m=JSON.parse(raw);validate(m,ident.fetch('group'),user)
    need(ident.values_at('uid','gid')==m.fetch('owner').values_at('uid','gid'),'UID/GID utilizator diferit.')
    need(m.fetch('ports').length==173,'Registrul din manifest difera de cele 173 de porturi.')
    puts "GG_MANIFEST_TOTAL entries=#{m.fetch('trees').values.sum{|v|v['entries']}} logical_bytes=#{m.fetch('trees').values.sum{|v|v['bytes']}}"
    mark=contained(tx,'data-confirmed')
    lock=contained(tx,'offline-resume.lock')
    need(!lexist(lock) || (File.lstat(lock).file? && File.lstat(lock).uid==0 && (File.lstat(lock).mode&077)==0),'Lock invalid.')
    File.open(lock,File::RDWR|File::CREAT,0600) do |l|
      need(l.flock(File::LOCK_EX|File::LOCK_NB),'Alta reluare este activa.')
      if lexist(mark)
        need(secure_file(mark,64).strip=='confirmed','Bon final nevalid.')
        account(m.fetch('account'),false)
        puts 'GG_DATA_ALREADY_CONFIRMED; nu recopiez si nu republic.'
      else
        need(!lexist(tx+'/backup') && !lexist(tx+'/offline-publish.json') && !lexist(tx+'/D-System-Reference'),'Publicare partiala posibila; nu suprascriu.')
        stage=secure_directory(contained(DATA,'private/var/tmp/'+TX))
        payload=secure_directory(contained(stage,'payload'))
        reference=secure_directory(contained(stage,'D-System-Reference'))
        need([tx,stage,payload,reference].all?{|p|File.stat(p).dev==File.stat(DATA).dev},'Staging/backup nu sunt pe acelasi Data.')
        receipt=contained(tx,'offline-stage-ready')
        if lexist(receipt);need(secure_file(receipt,256).strip==EXPECTED,'Bon offline alterat.');end
        busy;account(m.fetch('account'),false)
        need(free_bytes(DATA)>=1024**3,'Sub 1 GiB liber pe Data; nu public.')
        # Only the top-level paths to be moved; do not enumerate children.
        plan=m.fetch('paths').map do |rel|
          src=contained(payload,rel,true);dst=contained(DATA,rel,true)
          need(lexist(src),'Lipseste radacina staging: '+rel)
          need(File.lstat(src).dev==File.stat(DATA).dev,'Sursa mutarii nu este pe Data: '+rel)
          # Required directory roots must not be symlinks.
          if base_paths(user).include?(rel)
            need(File.lstat(src).directory? && !File.symlink?(src),'Radacina staging invalida: '+rel)
          end
          need(!lexist(dst) || File.lstat(dst).dev==File.stat(DATA).dev,'Destinatie pe alt volum: '+rel)
          [rel,lexist(dst)]
        end
        target(ident['group'],user,ident['boot']);busy;account(m.fetch('account'),false)
        puts 'GG_REUSE_OFFLINE_VERIFICATION; fara scanare/hash fisiere, fara rsync, fara teste'
        evidence={'schema'=>1,'manifest_sha256'=>EXPECTED,'boot'=>ident['boot'],'prior_offline_payload_proof'=>'GG_RESUME_STAGE_VERIFIED payload, owner log 05.12.2026','verification_basis'=>'owner explicitly confirms offline inventory and critical/reference hashes; requests no repeat','live_metadata_and_critical_hashes'=>'not_repeated_by_owner_request','reference_hashes'=>'owner_confirmed_not_repeated','reference_flags'=>'not_modified; prior mismatch; inactive_reference_only'}
        proof=contained(tx,'online-publish-only-R3.json')
        if lexist(proof)
          old=JSON.parse(secure_file(proof));need(old['manifest_sha256']==EXPECTED,'Bon de audit anterior nepotrivit.')
          # Preserve any existing evidence, don't overwrite it.
          proof=contained(tx,'online-publish-only-R3-'+Time.now.utc.strftime('%Y%m%dT%H%M%SZ')+'.json')
        end
        write_new(proof,JSON.pretty_generate(evidence)+"\n")
        # Dedicated account, not a copy of the donor's Directory Services DB.
        account(m.fetch('account'),true)
        target(ident['group'],user,ident['boot']);busy
        # Publication engine is the original R1 --finish rename/backup protocol.
        write_new(tx+'/offline-publish.json',JSON.generate({'schema'=>1,'manifest_sha256'=>EXPECTED,'paths'=>plan,'mode'=>'online-publish-only-R3','boot'=>ident['boot']}))
        moved=[];backups=[];ref_moved=false;committed=false
        begin
          plan.each do |rel,had|
            src=contained(payload,rel,true);dst=contained(DATA,rel,true);bk=contained(tx,'backup/'+rel,true)
            makeparents(File.dirname(dst),DATA,user)
            need(lexist(dst)==had,'Destinatie schimbata: '+rel)
            Thread.handle_interrupt(Interrupt=>:never) do
              if had;FileUtils.mkdir_p(File.dirname(bk),mode:0700);File.rename(dst,bk);backups<<[dst,bk];end
              File.rename(src,dst);moved<<[src,dst]
            end
            puts 'INSTALAT '+rel
          end
          Thread.handle_interrupt(Interrupt=>:never) do
            File.rename(reference,tx+'/D-System-Reference');ref_moved=true
          end
          # Renames on the same Data filesystem preserve the staged file contents.
          # No post-publication recursive check or file hash pass.
          target(ident['group'],user,ident['boot'])
          Thread.handle_interrupt(Interrupt=>:never) do
            write_new(mark,"confirmed\n");committed=true
          end
        rescue Exception=>e
          unless committed
            errors=[]
            if ref_moved;begin;File.rename(tx+'/D-System-Reference',reference);rescue SystemCallError=>x;errors<<x.message;end;end
            moved.reverse_each{|src,dst|begin;File.rename(dst,src);rescue SystemCallError=>x;errors<<x.message;end}
            backups.reverse_each{|dst,bk|begin;need(!lexist(dst),'Destinatie ocupata: '+dst);File.rename(bk,dst);rescue StandardError=>x;errors<<x.message;end}
            warn(errors.empty? ? 'GG_PUBLICATION_ROLLBACK_OK; contul dedicat poate ramane creat; jurnalul pastrat.' : 'GG_PUBLICATION_ROLLBACK_INCOMPLETE '+JSON.generate(errors))
          end
          raise e
        end
      end
      puts "GG_D_TO_E_DATA_READY ports=#{m['ports'].length} transaction=#{tx}"
      puts 'GG_D_SYSTEM_REFERENCE_ONLY '+tx+'/D-System-Reference'
      puts 'GG_OUTSIDE_UNHANDLED '+JSON.generate(m.fetch('outside_unhandled',[]))
      # xcode-select updates the developer directory selection on Data, not /usr/bin.
      begin
        unless lexist(tx+'/xcode-select-before.txt')
          old,st=Open3.capture2e('/usr/bin/xcode-select','-p');write_new(tx+'/xcode-select-before.txt',old)
        end
        puts 'GG_XCODE_SELECT='+ (system('/usr/bin/xcode-select','--switch','/Library/Developer/CommandLineTools') ? '0' : 'FAIL_DEFERRED')
      rescue StandardError=>e;warn 'GG_XCODE_SELECT_DEFERRED '+e.message;end
      puts 'GG_FINALIZE_DATA_DONE; testarea ramane proprietarului; niciun System/HAO/EFI/snapshot modificat.'
    end
  end
end
