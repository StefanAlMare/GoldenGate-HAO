require 'base64'
require 'digest'
require 'json'
require 'tempfile'
require 'tmpdir'
require 'open3'
STDOUT.sync=true
BUILD='26B131'
BASE='/usr/lib/hao/definitions'
SUP='/Library/Application Support'
APP=SUP+'/hao'
UP=APP+'/definitions'
IF='/usr/lib/hao/if'
MARK='com.goldengate.hao.systemic.v1'
FMT=%w[walk call objc-enum ifunit]
APPROVED=JSON.parse(Base64.strict_decode64('eyJmb3VuZGF0aW9uLWNhbGVuZGFyIjogWyI1MTE5YzAyZmVjY2QzYzIwOTg1OGEyZDllNzI1YzcxOCIsICJTRUZQU1VZd01RQUNBQUFBUUFBQUFGRVp3Qy9zelR3Z21GaWkyZWNseHhnQkFBQUFHQUFBQUZnQUFBQkFBUUFBbUFFQUFBQUFBQUFpSUxUR0ZzL1NYd0VBQUFETEFBQUFBQUFBQUFBQUFBQUFBQUpMQUFBQUFBQmZKSE14TUVadmRXNWtZWFJwYjI0eE5FUmhkR1ZEYjIxd2IyNWxiblJ6VmpoallXeGxibVJoY2poMGFXMWxXbTl1WlRObGNtRTBlV1ZoY2pWdGIyNTBhRE5rWVhrMGFHOTFjalp0YVc1MWRHVTJjMlZqYjI1a01UQnVZVzV2YzJWamIyNWtOM2RsWld0a1lYa3dUemRQY21ScGJtRnNOM0YxWVhKMFpYSXhNWGRsWld0UFprMXZiblJvTUhKVE5GbGxZWEl3YURkR2IzSlhaV1ZyYzFVd1FXTkJPRU5oYkdWdVpHRnlWbE5uWDBGQk1EUlVhVzFsUmpCV1UyZFRhVk5uUVRFelduUmpaa01BTUM0NExEZ3VNU3d4Tmk0NExESTBMakVzTXpJdU9DdzBNQzR4TERRNExqZ3NOVFl1TVN3Mk5DNDRMRGN5TGpFc09EQXVPQ3c0T0M0eExEazJMamdzTVRBMExqRXNNVEV5TGpnc01USXdMakVzTVRJNExqZ3NNVE0yTGpFc01UUTBMamdzTVRVeUxqRXNNVFl3TGpnc01UWTRMakVBIl0sICJza3lsaWdodC1idXR0b24iOiBbIjIxYWNhYmZhYjZjYzNlYzlhM2NmNmQ0ZDZiNjM3ZjVhIiwgIlNFRlBTVVl3TVFBQ0FBQUFRQUFBQUNHc3EvcTJ6RDdKbzg5dFRXdGpmMW9DQUFBQUdBQUFBSEFBQUFBckFBQUFtd0FBQUFBQUFBQ0RFbElQdXRQbFN3RUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBSkRBQUFBQUJZQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFKREFBQUFBQUJmUTBkVFNXNXdkWFJDZFhSMGIyNVRkR0YwWlFCZlUweFRTVzV3ZFhSQ2RYUjBiMjVUZEdGMFpRQT0iXSwgInNreWxpZ2h0LW1vZGlmaWVyIjogWyIyMWFjYWJmYWI2Y2MzZWM5YTNjZjZkNGQ2YjYzN2Y1YSIsICJTRUZQU1VZd01RQUNBQUFBUUFBQUFDR3NxL3EyekQ3Sm84OXRUV3RqZjFvQ0FBQUFHQUFBQUhBQUFBQTFBQUFBcFFBQUFBQUFBQUJncFFQWTNXYmN4UUVBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUpEQUFBQUFCc0FBQUFBQUFBQUFBQUFBQUFBQUFBQUFBSkRBQUFBQUFCZlEwZFRTVzV3ZFhSTmIyUnBabWxsY2t0bGVWTjBZWFJsQUY5VFRGTkpibkIxZEUxdlpHbG1hV1Z5UzJWNVUzUmhkR1VBIl0sICJ3ZWF0aGVyLWN1cnJlbnQiOiBbImU4N2JhODJlODlkNjM3NWZhOTNiNjRiZGU5MDRhNjhkIiwgIlNFRlBTVVl3TVFBQ0FBQUFRQUFBQU9oN3FDNkoxamRmcVR0a3Zla0VwbzBCQUFBQUdBQUFBRmdBQUFCdEJBQUF4UVFBQUFBQUFBQnJjTFBna1dUMmdBRUFBQUJ2QXdBQTBnTUFBQUFBQUFBQUFBSkxBQUFBQUFCZkpITXhNRmRsWVhSb1pYSkxhWFF3TjBOMWNuSmxiblJCTUZZMFpHRjBaVEV3WTJ4dmRXUkRiM1psY2pCbFJqTk1iM2N3WlVZelRXbGtNR1ZHTkVocFoyZ3daVVl4TUVKNVFXeDBhWFIxWkdVNVkyOXVaR2wwYVc5dU1UQnplVzFpYjJ4T1lXMWxPR1JsZDFCdmFXNTBPR2gxYldsa2FYUjVNakp3Y21WamFYQnBkR0YwYVc5dVNXNTBaVzV6YVhSNU9IQnlaWE56ZFhKbE1GUTFWSEpsYm1ReE5ISmhhVzVtWVd4c1FXMXZkVzUwTURoemJtOTNabUZzYkZjd01ESXhjR0Z6ZEVodmRYSlFjbVZqYVhCcGRHRjBhVzl1ZDBvMFZIbHdaVEI1TWpGVGFYaEliM1Z5YzFCeVpXTnBjR2wwWVhScGIyNTNTalJVZVhCbE1Ia3lPRlIzWlc1MGVVWnZkWEpJYjNWeWMxQnlaV05wY0dsMFlYUnBiMjUzU2pSVWVYQmxNRFJ1WlhoMGVqRXpVSEpsWTJsd2FYUmhkR2x2Ym5kS05GUjVjR1V3TWpWdVpYaDBVMmw0U0c5MWNuTlFjbVZqYVhCcGRHRjBhVzl1ZDBvMFZIbHdaVEF6TW01bGVIUlVkMlZ1ZEhsR2IzVnlTRzkxY25OUWNtVmphWEJwZEdGMGFXOXVkMG8wVkhsd1pUQXlNV0Z3Y0dGeVpXNTBVSEpsWTJsd2FYUmhkR2x2YmxNd01UQnBjMFJoZVd4cFoyaDBNVEYwWlcxd1pYSmhkSFZ5WlRFNVlYQndZWEpsYm5SVVpXMXdaWEpoZEhWeVpURTFhR2xuYUZSbGJYQmxjbUYwZFhKbE1UUnNiM2RVWlcxd1pYSmhkSFZ5WlRkMWRrbHVaR1Y0TVRCMmFYTnBZbWxzYVhSNU5IZHBibVE0YldWMFlXUmhkR0ZCUXpFd1JtOTFibVJoZEdsdmJqUkVZWFJsVmw5VE5HUkJRVEExUTJ4dmRXUm1ha3N3VmtGQk1FRTVRMjl1WkdsMGFXOXVUMU5UUVRkZk1URk5aV0Z6ZFhKbGJXVnVkRlo1VTI4eE4wNVRWVzVwZEZSbGJYQmxjbUYwZFhKbFEwZFRaRUV4TlY5NVUyOHhNVTVUVlc1cGRGTndaV1ZrUTBkQk1UVmZlVk52TVRST1UxVnVhWFJRY21WemMzVnlaVU5IUVVFd09GQnlaWE56ZFhKbFZUQlBRVUV3TVROUWNtVmphWEJwZEdGMGFXOXVWekJXUVRJNFgwRkJNREV6VUhKbFkybHdhWFJoZEdsdmJuZEtORlI1Y0dWV1FUTXdYMEV6TUY5Qk16QmZRVE13WDBFek1GOUJRVEF5TVVGd2NHRnlaVzUwVUhKbFkybHdhWFJoZEdsdmJsTXdWbE5pUVRFNFgwRXhPRjlCTVRoZlUyZEJNek5mUVVFM1ZWWkpibVJsZUZaQk1UVmZlVk52TVRKT1UxVnVhWFJNWlc1bmRHaERSMEZCTkZkcGJtUldRVUV3UVRoTlpYUmhaR0YwWVZaMFkyWkRBREF1T0N3NExqZ3NNVFl1T0N3eU5DNDRMRE15TGpnc05EQXVPQ3cwT0M0NExEVTJMamdzTmpRdU9DdzNNaTQ0TERnd0xqRXNPRGd1T0N3NU5pNDRMREV3TkM0NExERXhNaTQ0TERFeU1DNDRMREV5T0M0NExERXpOaTQ0TERFME5DNDRBREkyUWpFek1TQkRkWEp5Wlc1MFYyVmhkR2hsY2k1cGJtbDBPaUF4T1NCQlVrMDJOQ0J6ZEdGamF5QnBibkIxZEhNc0lIZHBkR2dnYVhORVlYbHNhV2RvZENCaElHSjVkR1VnWVhRZ2IyWm1jMlYwSURnd095QkpiblJsYkNCamIyNXpkVzFsY3lCMmFYTnBZbWxzYVhSNUxDQjNhVzVrSUdGdVpDQnRaWFJoWkdGMFlTQmhkQ0J1WVhScGRtVWdjMnh2ZEhNZ01UZ3RNakFBIl19')).transform_values{|v|{'uuid'=>v[0],'raw'=>Base64.strict_decode64(v[1])}}
# Compose content only. Callers must validate the chosen inputs and completed output
# using the same installed HAO runtime, and retain responsibility for any publication.
require 'base64'
require 'digest'
module GGCompose
  extend self
  HASH_MASK = (1 << 64) - 1
  HEADER = 'a8V2a16V4Q<2'.freeze
  RECORD = 'V4vC4v'.freeze
  LIMIT = 64 << 20
  GROUPS = {
    'skylight-button' => ['21acabfab6cc3ec9a3cf6d4d6b637f5a', 'a0bb9d28b8c3b030cbebd2b995d4470269e7c3955ff208b2f7fc5a1ded520a1f'],
    'skylight-modifier' => ['21acabfab6cc3ec9a3cf6d4d6b637f5a', '9f298b9fd7a3196ade14f2aafb3a3c9a8d1679eba4bdf2148bdf2623863e67e4'],
    'foundation-calendar' => ['5119c02feccd3c209858a2d9e725c718', '1a1220644804cd8b9ea448d9a55421dcd3742b8542862fc54c48d2c11541d48d'],
    'weather-current' => ['e87ba82e89d6375fa93b64bde904a68d', '3ee79384107ee0debe61772a0d748936e01f6473bcef0f85bc8e768b23fc6fec']
  }.freeze
  TABLE = {
    'type'=>:walk, 'require'=>:walk, 'layout'=>:walk, 'override'=>:walk, 'image'=>:walk,
    'call'=>:call, 'value'=>:call, 'objc-enum'=>:enums, 'ifunit'=>:units
  }.freeze

  def hash64(payload)
    n = payload.bytesize
    h = (0x9e3779b97f4a7c15 * (n + 1)) & HASH_MASK
    i = 0
    while n - i >= 8
      word = payload.byteslice(i, 8).unpack1('Q<')
      h = ((h ^ word) * 0xff51afd7ed558ccd) & HASH_MASK
      h ^= h >> 29
      i += 8
    end
    rest = n - i
    word = payload.byteslice(i, rest).ljust(8, "\0").unpack1('Q<')
    h = ((h ^ word ^ (rest << 56)) * 0xc4ceb9fe1a85ec53) & HASH_MASK
    h ^ (h >> 32)
  end

  def unit_read(uuid, data)
    raise 'ifunit_size' unless (64..LIMIT).cover?(data.bytesize)
    magic, ver, hs, id, n, rs, so, ss, size, hash = data.unpack(HEADER)
    unless magic == "HAOIF01\0" && ver == 2 && hs == 64 && id.unpack1('H*') == uuid &&
           rs == 24 && n <= (1 << 20) && so == 64 + n * 24 && ss >= 1 && so + ss == size && size == data.bytesize
      raise 'ifunit_layout_or_identity'
    end
    raise 'ifunit_hash' unless hash64(data.byteslice(64, size-64)) == hash
    strtab = data.byteslice(so, ss).b
    raise 'ifunit_strtab' unless strtab.getbyte(0) == 0 && strtab.getbyte(-1) == 0
    string_at = lambda do |off|
      raise 'ifunit_string_offset' if off >= ss
      strtab.byteslice(off, strtab.index("\0", off) - off)
    end
    rows = {}
    previous = nil
    n.times do |index|
      no, eo, wo, to, am, cls, kind, flags, rm, reserved = data.byteslice(64 + index * 24, 24).unpack(RECORD)
      name = string_at.call(no)
      raise 'ifunit_record_order_or_flags' if name.empty? || (previous && previous >= name) ||
        reserved != 0 || cls > 3 || flags > 15 || rm > 3
      previous = name
      rows[name] = [cls, kind, flags, am, rm, string_at.call(eo), string_at.call(wo), string_at.call(to)]
    end
    rows
  end

  def unit_build(uuid, rows)
    raise 'ifunit_uuid' unless /\A[0-9a-f]{32}\z/.match?(uuid)
    strtab = +"\0".b
    offsets = { ''.b => 0 }
    add = lambda do |str|
      offsets.fetch(str) do
        offsets[str] = strtab.bytesize
        strtab << str << "\0"
        offsets.fetch(str)
      end
    end
    body = +''.b
    rows.keys.sort.each do |name|
      cls, kind, flags, am, rm, enc, why, thunk = rows.fetch(name)
      body << [add.call(name), add.call(enc), add.call(why), add.call(thunk),
               am, cls, kind, flags, rm, 0].pack(RECORD)
    end
    payload = body + strtab
    size = 64 + payload.bytesize
    raise 'ifunit_output_size' if size > LIMIT || rows.size > (1 << 20)
    head = ["HAOIF01\0", 2, 64, [uuid].pack('H*'), rows.size, 24, 64+body.bytesize, strtab.bytesize, size, hash64(payload)].pack(HEADER)
    raw = head + payload
    raise 'ifunit_roundtrip' unless unit_read(uuid, raw) == rows
    raw
  end

  def tables(src)
    result = {walk: [], call: [], enums: [], units: []}
    src.fetch(:body).b.split("\n").each do |line|
      fields = line.partition('#').first.split
      result.fetch(TABLE.fetch(fields.first)) << line unless fields.empty?
    end
    result
  end

  def merge_rows!(dest, rows)
    rows.each do |name, value|
      raise "ifunit_conflict: #{name}" if dest.key?(name) && dest.fetch(name) != value
      dest[name] = value
    end
  end

  def compose(base, update, groups, direct, approved)
    bv = base.fetch(:version)
    uv = update.fetch(:version)
    raise 'invalid_version' unless [bv, uv].all? { |v| v.is_a?(Integer) && (0..2147483647).cover?(v) }
    raise 'empty_scope' if groups.empty?
    active = tables(base)
    tables(update).each { |key, lines| active[key] = lines if uv > bv && !lines.empty? }
    units = {}
    active.fetch(:units).each do |line|
      parts = line.partition('#').first.split
      raise 'ifunit_unexpected_fields' unless parts.length == 3 && /\A[[:xdigit:]]{32}\z/.match?(parts[1])
      uuid = parts[1].downcase
      raise 'ifunit_duplicate_uuid' if units.key?(uuid)
      units[uuid] = Base64.strict_decode64(parts.fetch(2))
    end
    desired = {}
    groups.uniq.sort.each do |group|
      uuid, sha = GROUPS.fetch(group)
      input = approved.fetch(group)
      raw = input.fetch('raw')
      raise "unapproved: #{group}" unless input.fetch('uuid') == uuid && Digest::SHA256.hexdigest(raw) == sha
      merge_rows!(desired[uuid] ||= {}, unit_read(uuid, raw))
    end
    desired.each do |uuid, required|
      if direct.key?(uuid)
        placed = unit_read(uuid, direct.fetch(uuid))
        raise "shadowed_direct_unit: #{uuid}" unless required.all? { |name, value| placed[name] == value }
      end
      original = units[uuid]
      merged = original ? unit_read(uuid, original) : {}
      old_size = merged.size
      merge_rows!(merged, required)
      units[uuid] = unit_build(uuid, merged) unless original && old_size == merged.size
    end
    active[:units] = units.keys.sort.map { |uuid| "ifunit #{uuid} #{Base64.strict_encode64(units.fetch(uuid))}" }
    output = active.values.flatten.map { |line| line + "\n" }.join.b
    raise 'definitions_size' if output.bytesize > LIMIT
    output
  end
end

def command(*args);Open3.capture3({'LC_ALL'=>'C'},*args);end
def sha(data);Digest::SHA256.hexdigest(data);end
def exists(path);File.lstat(path);true;rescue Errno::ENOENT;false;end
def guard_dir(p)
 s=File.lstat(p);raise 'untrusted_directory' unless s.directory? && s.uid==0 && s.mode & 022==0
 text,_,rc=command('/bin/ls','-ldne',p);raise 'directory_acl_unreadable' unless rc.success?
 text.lines.drop(1).each do |row|
  next if row.include?(' deny ')
  rights=row.split(' allow ',2)[1]
  raise 'directory_acl_conflict' unless rights && rights.strip.split(',').all?{|r| %w[read readattr readextattr readsecurity list search execute readlink synchronize file_inherit directory_inherit inherited limit_inherit only_inherit].include?(r)}
 end
end
def validate_file(path,version,allow_caller=false,report_stage=nil)
 args=['/usr/libexec/hao','--defs-check']
 args << '--no-owner-check' if allow_caller
 txt,err,rc=command(*args,path)
 header="#{path}: accepted: format 1, build #{BUILD}, version #{version}"
 rows={}
 txt.each_line do |line|
   m=line.match(/^\s*(walk|call|objc-enum|ifunit)\s+(\d+)(?:\s|$)/)
   rows[m[1]]=m[2].to_i if m
 end
 accepted=rc.success? && txt.lines.map(&:chomp).include?(header) && (FMT-rows.keys).empty?
 if report_stage
   policy=allow_caller ? 'private_test' : 'production'
   if accepted
     puts "GG_HAO_NATIVE_CHECK stage=#{report_stage} policy=#{policy} status=accepted "+FMT.map{|k|"#{k}=#{rows[k]}"}.join(' ')
   else
     # The CLI writes refusals to stderr; its accepted header and table rows
     # are on stdout. Print one bounded diagnostic only for our staged bytes.
     prefix="#{path}: refused: "
     msg=[err,txt].flat_map(&:lines).find{|line|line.start_with?(prefix)}
     if msg
       reason=msg.delete_prefix(prefix).encode('UTF-8',invalid: :replace,undef: :replace).gsub(/[[:cntrl:]]/,' ').strip[0,220]
     else
       reason=rc.success? ? 'unexpected acceptance header or incomplete row counts' : 'no recognized refusal from native validator'
     end
     puts "GG_HAO_NATIVE_CHECK stage=#{report_stage} policy=#{policy} status=refused exit=#{rc.exitstatus || 'signal'} reason=#{reason}"
   end
 end
 accepted ? rows : nil
end
def validate_plan(raw,version,units)
 # In explicit mode a root-owned sticky directory is allowed as an ancestor,
 # but the immediate parent of the file must be privately writable.
 Dir.mktmpdir('gg-hao-plan-', '/private/tmp') do |dir|
   st=File.lstat(dir)
   raise 'untrusted_private_plan_directory' unless st.directory? && st.owned? && (st.mode & 0777)==0700
   path=File.join(dir,'candidate.part')
   File.open(path,File::WRONLY|File::CREAT|File::EXCL,0600){|f|f.binmode;f.write(raw);f.flush}
   puts "GG_HAO_PLAN_INPUT version=#{version} bytes=#{raw.bytesize} sha256=#{sha(raw)} ifunits=#{units.size}"
   rows=validate_file(path,version,true,'plan')
   raise 'private_native_validator_rejected_package' unless rows
   raise 'plan_ifunit_count_differs' unless rows['ifunit']==units.size
 end
end
def choose(dir, ignored_path=nil)
 empty={version:0,body:''.b,path:'',sha:'-',units:{},rows:{}}
 return empty unless exists(dir)
 Dir.entries(dir).map{|n|m=n.match(/\A26B131-([1-9]\d{0,9})\.haodefs\z/);m && m[1].to_i<=2147483647 ? m[1].to_i : nil}.compact.sort.reverse_each do |v|
   path=File.join(dir,"#{BUILD}-#{v}.haodefs");next if path==ignored_path
   rows=validate_file(path,v);next unless rows
   raw=File.binread(path);head,digest,body=raw.split("\n",3)
   raise 'package_changed_during_inventory' unless head=="hao-defs 1 build=#{BUILD} version=#{v}" && digest=="sha256 #{sha(body)}"
   units={};body.each_line do |line|
     fields=line.split('#',2)[0].split
     units[fields[1].downcase]=Base64.strict_decode64(fields[2]) if fields.first=='ifunit'
   end
   return {version:v,body:body,path:path,sha:sha(raw),units:units,rows:rows}
 end
 empty
end
# Native accepts binary IF trust before refusing its content as a text definitions package.
def direct_ok(path)
 return false unless File.lstat(path).file?
 out,_,rc=command('/usr/libexec/hao','--defs-check',path)
 text=out.delete_prefix(path+': refused: ').strip
 rc.exitstatus==1 && (text=='not a hao definitions file' || text.match?(/\Agroup [0-9]+, not wheel\z/))
end
def semantic(raw)
 # The source package (or our candidate) has passed the native validator. This
 # local decoder is only for comparing/checking named rows, never for admission.
 return {} unless raw && raw.bytesize>=64
 magic,ver,hs,uid,n,stride,off,len,fs,_=raw.unpack('a8VVa16VVVVQ<Q<')
 raise 'invalid_IF_header' unless magic=="HAOIF01\0" && ver==2 && hs==64 && stride==24 && off==64+n*24 && fs==raw.bytesize && off+len==fs
 tab=raw.byteslice(off,len);result={}
 n.times do |i|
   a=raw.byteslice(64+i*24,24).unpack('V4vC4v')
   values=a[0,4].map{|k| z=tab.index("\0",k);raise 'invalid_IF_string' unless z;tab.byteslice(k,z-k)}
   result[values.shift]=[values,a.drop(4)]
 end
 result
end
def inventory(ignored_update=nil)
 b=choose(BASE);u=choose(UP,ignored_update)
 chosen=u[:version]>b[:version] && !u[:units].empty? ? u : b
 checks={};direct={}
 APPROVED.values.map{|v|v['uuid']}.uniq.each do |uuid|
   p=File.join(IF,uuid)
   if exists(p)
     if direct_ok(p) && File.size(p)<=64*1024*1024
       direct[uuid]=File.binread(p);checks[uuid]=sha(direct[uuid])
     else
       checks[uuid]='untrusted'
     end
   end
 end
 sig=sha(JSON.generate([b[:version],b[:sha],u[:version],u[:sha],checks.sort]))
 [b,u,chosen,direct,checks,sig]
end
def status(inv,g)
 _,_,chosen,direct,checks,_=inv;meta=APPROVED.fetch(g);uuid=meta.fetch('uuid')
 return 'blocked_direct_untrusted' if checks[uuid]=='untrusted'
 source=direct[uuid] || chosen[:units][uuid]
 return 'missing' unless source
 live=semantic(source);needed=semantic(meta['raw'])
 return 'present' if needed.all?{|k,v|live[k]==v}
 return 'blocked_direct_precedence' if direct[uuid]
 return 'conflicting_symbol' if needed.any?{|k,v|live.key?(k) && live[k]!=v}
 'missing'
end
def cleanup(mask)
 [[UP,2],[APP,1]].each do |d,bit|
   next if mask & bit==0
   begin;guard_dir(d);Dir.rmdir(d);rescue Errno::ENOTEMPTY,Errno::EEXIST,Errno::ENOENT;end
 end
end
def proof(p)
 text,_,rc=command('/usr/bin/xattr','-p',MARK,p)
 return nil unless rc.success?
 v=JSON.parse(text)
 return nil unless v.is_a?(Hash) && [1,2].include?(v['schema']) && hex_digest?(v['sha256']) &&
   v['version'].is_a?(Integer) && (1..2147483647).cover?(v['version']) &&
   v['created'].is_a?(Integer) && (0..3).cover?(v['created']) &&
   v['scopes'].is_a?(Array) && !v['scopes'].empty? && (v['scopes']-APPROVED.keys).empty? &&
   (v['previous_sha256']=='-' || hex_digest?(v['previous_sha256']))
 if v['schema']==2
   return nil unless %w[pending confirmed].include?(v['phase']) && hex_digest?(v['previous_inventory'])
 end
 v
rescue JSON::ParserError
 nil
end
def hex_digest?(v);v.is_a?(String) && /\A[0-9a-f]{64}\z/.match?(v);end
def owned_file?(path)
 s=File.lstat(path)
 s.file? && s.uid==0 && s.gid==0 && (s.mode & 022)==0
end
def write_receipt(path,value)
 _,_,rc=command('/usr/bin/xattr','-w',MARK,JSON.generate(value),path)
 raise 'receipt_cannot_be_recorded' unless rc.success? && proof(path)==value
 File.open(path,'r'){|f|f.fsync}
end
def row_result(mode,p,ver,rows,units,scopes,digest)
 puts "GG_HAO_RESULT #{mode} #{ver} #{digest} #{rows}"
 scopes.each{|g|u=APPROVED[g]['uuid'];puts "GG_HAO_SCOPE #{g} #{semantic(units.fetch(u)).size}"}
end
def pending_path(b,u)
 v=[b[:version],u[:version]].max+1
 v+=1 while v<=2147483647 && exists(File.join(UP,"#{BUILD}-#{v}.haodefs"))
 raise 'no_available_package_version' unless v<=2147483647
 [v,File.join(UP,"#{BUILD}-#{v}.haodefs")]
end
def prepare(inv,scopes)
 b,u,_,direct,_,_=inv
 if u[:version]>0 && (r=proof(u[:path])) && r['phase']=='pending'
   raise 'previous_transaction_pending'
 end
 raise 'scope_not_eligible_for_change' unless !scopes.empty? && scopes.all?{|g|status(inv,g)=='missing'}
 # The composer preserves the effective tables, including entire IF units for unrelated UUIDs.
 body=GGCompose.compose(b,u,scopes,direct,APPROVED)
 v,p=pending_path(b,u)
 raw="hao-defs 1 build=#{BUILD} version=#{v}\nsha256 #{sha(body)}\n".b+body
 [raw,v,p]
end
def extract_units(raw)
 _,_,body=raw.split("\n",3);units={}
 body.each_line{|l|ts=l.split('#',2)[0].split;units[ts[1].downcase]=Base64.strict_decode64(ts[2]) if ts[0]=='ifunit'}
 units
end
def recorded_operation(mode,expected)
 latest=choose(UP)
 if %w[undo confirm].include?(mode)
   v,hash=expected.split(':',2)
   raise 'invalid_transaction_receipt' unless v && /\A[1-9]\d{0,9}\z/.match?(v) && v.to_i<=2147483647 && hex_digest?(hash)
   p=File.join(UP,"#{BUILD}-#{v}.haodefs")
   unless exists(p)
     return puts('GG_HAO_ROLLBACK already_absent') if mode=='undo'
     raise 'candidate_missing'
   end
 else
   if mode=='recover'
     return puts('GG_HAO_RECOVERY no_pending') unless latest[:version]>0
   else
     return puts('GG_HAO_ROLLBACK no_data_package') unless latest[:version]>0
   end
   p=latest[:path];hash=latest[:sha]
 end
 r=proof(p)
 if mode=='recover' && (!r || r['phase']!='pending')
   return puts('GG_HAO_RECOVERY no_pending')
 end
 raise 'unexpected_receipt_owner' unless owned_file?(p)
 raise 'latest_package_is_not_our_transaction' unless r && File.basename(p)=="#{BUILD}-#{r['version']}.haodefs"
 raise 'package_changed_since_install' unless r['sha256']==hash && sha(File.binread(p))==hash
 raise 'candidate_superseded_or_not_admitted' unless latest[:path]==p && latest[:sha]==hash
 before=inventory(p)
 raise 'previous_update_changed_since_install' unless before[1][:sha]==r['previous_sha256']
 if r['schema']==2 && before.last!=r['previous_inventory']
   raise 'previous_inventory_changed_since_install'
 end
 if mode=='confirm'
   raise 'legacy_receipt_has_no_confirmation' unless r['schema']==2
   active=inventory
   raise 'candidate_scope_not_effective' unless active[2][:sha]==hash &&
       r['scopes'].all?{|scope|status(active,scope)=='present' && !active[4].key?(APPROVED.fetch(scope).fetch('uuid'))}
   write_receipt(p,r.merge('phase'=>'confirmed')) if r['phase']!='confirmed'
   puts "GG_HAO_CONFIRMED version=#{r['version']} sha256=#{hash}"
   return
 end
 File.unlink(p)
 cleanup(r['created'])
 raise 'previous_inventory_not_restored' unless inventory.last==before.last
 puts "GG_HAO_ROLLBACK removed_version=#{r['version']} sha256=#{hash} profiles=#{r['scopes'].join(',')} restored_inventory=#{before.last}"
end

# A different OS build cannot natively validate 26B131 definitions. Remove only
# the latest recorded file of the old build in Data; do not inventory or modify
# the active build. Provenance is the root-owned transaction xattr plus file hash.
def rollback_old_build(mode, expected)
 versions = exists(UP) ? Dir.children(UP).map do |name|
   m=/\A26B131-([1-9]\d{0,9})\.haodefs\z/.match(name)
   m[1].to_i if m && m[1].to_i<=2147483647
 end.compact.sort : []
 if mode=='undo'
   v,h=expected.split(':',2)
   raise 'invalid_transaction_receipt' unless v && /\A[1-9]\d{0,9}\z/.match?(v) && v.to_i<=2147483647 && hex_digest?(h)
   return puts('GG_HAO_ROLLBACK already_absent') unless versions.include?(v.to_i)
   raise 'candidate_superseded_or_not_admitted' unless versions.last==v.to_i
 elsif versions.empty?
   return puts('GG_HAO_ROLLBACK no_data_package')
 end
 version=versions.last
 path=File.join(UP,"#{BUILD}-#{version}.haodefs")
 raise 'unexpected_receipt_owner' unless owned_file?(path)
 receipt=proof(path)
 raise 'latest_package_is_not_our_transaction' unless receipt && receipt['schema']==2 && receipt['version']==version
 hash=receipt['sha256']
 raise 'package_changed_since_install' if mode=='undo' && hash!=h
 raise 'invalid_archive_size' unless File.size(path)<=GGCompose::LIMIT
 File.open(path,'rb') do |owned|
   raw=owned.read
   header,digest,body=raw.split("\n",3)
   raise 'package_changed_since_install' unless sha(raw)==hash && body &&
     header=="hao-defs 1 build=#{BUILD} version=#{version}" && digest=="sha256 #{sha(body)}"
   if receipt['previous_sha256']!='-'
     found=versions[0...-1].any? do |old|
       previous=File.join(UP,"#{BUILD}-#{old}.haodefs")
       owned_file?(previous) && File.size(previous)<=GGCompose::LIMIT && sha(File.binread(previous))==receipt['previous_sha256']
     end
     raise 'previous_update_changed_since_install' unless found
   end
   raise 'package_changed_since_install' unless File.identical?(owned,path) && proof(path)==receipt
   File.unlink(path)
 end
 cleanup(receipt['created'])
 puts "GG_HAO_ROLLBACK removed_version=#{version} sha256=#{hash} scope=archived_build_data_only"
end

def run_transaction(args)
 mode=args.shift
 raise 'bad_mode' unless %w[inventory plan apply verify undo rollback confirm recover].include?(mode)
 if %w[apply undo rollback confirm recover].include?(mode);raise 'root_required' unless Process.euid==0;end
 b,_,s=command('/usr/sbin/sysctl','-n','kern.osversion')
 raise 'unsupported_build_or_HAO' unless s.success? && /\A[0-9]{2}[A-Z][0-9]+[a-z]?\z/.match?(b.strip)
 if b.strip!=BUILD && %w[rollback undo].include?(mode)
   raise 'unexpected_arguments' unless args.length==(mode=='undo' ? 1:0)
   [ '/', '/Library',SUP,APP,UP].each{|d|guard_dir(d) if exists(d)}
   File.open(SUP,'r') do |lock|
     raise 'transaction_busy' unless lock.flock(File::LOCK_EX|File::LOCK_NB)
     rollback_old_build(mode,args.first.to_s)
   end
   return
 end
 f,_,rc=command('/usr/libexec/hao','--defs-formats')
 raise 'unsupported_build_or_HAO' unless s.success? && rc.success? && b.strip==BUILD && f.lines.any?{|l|l.strip=='1'}
 if %w[rollback undo confirm recover].include?(mode)
   raise 'unexpected_arguments' unless args.length==(%w[undo confirm].include?(mode) ? 1:0)
   [ '/', '/Library',SUP,APP,UP].each{|d|guard_dir(d) if exists(d)}
   File.open(SUP,'r'){|lk|raise 'transaction_busy' unless lk.flock(File::LOCK_EX|File::LOCK_NB);recorded_operation(mode,args.first.to_s)}
   return
 end
 inv=inventory;b,u,chosen,direct,checks,sig=inv
 if mode=='inventory'
   raise 'unexpected_arguments' unless args.empty?
   puts "GG_HAO_INVENTORY #{sig}"
   APPROVED.each_key{|g|puts "GG_HAO_STATE #{g} #{status(inv,g)}"}
   return
 end
 if mode=='verify'
   raise 'unexpected_arguments' unless args.empty?
   r=exists(u[:path]) && proof(u[:path]) if u[:version]>0
   raise 'no_owned_active_package' unless r && r['sha256']==u[:sha] && chosen[:path]==u[:path] && r['scopes'].all?{|g| status(inv,g)=='present' && !checks.key?(APPROVED[g]['uuid'])}
   row_result('verify',u[:path],u[:version],u[:rows]['ifunit'],u[:units],r['scopes'],u[:sha]);puts "GG_HAO_RECEIPT phase=#{r['phase'] || 'legacy'}";return
 end
 expected=args.shift.to_s;scopes=args
 raise 'inventory_changed' unless expected==sig
 raise 'unknown_or_duplicate_scope' unless (scopes-APPROVED.keys).empty? && scopes.uniq==scopes
 raw,v,p=prepare(inv,scopes);digest=sha(raw);units=extract_units(raw)
 if mode=='plan'
   validate_plan(raw,v,units)
   row_result('plan',p,v,units.size,units,scopes,digest);return
 end
 [ '/', '/Library',SUP].each{|d|guard_dir(d)}
 File.open(SUP,'r') do |lock|
   raise 'transaction_busy' unless lock.flock(File::LOCK_EX|File::LOCK_NB)
   created=0;stage=nil;published=false;complete=false
   begin
     [[APP,1],[UP,2]].each do |d,bit|
       unless exists(d);Dir.mkdir(d,0755);created|=bit;File.chown(0,0,d);File.chmod(0755,d);end
       guard_dir(d)
     end
     raise 'changed_before_publication' unless inventory.last==expected && !exists(p)
     stage=Tempfile.create(['.gg-systemic-','.part'],UP)
     stage.binmode;stage.write(raw);stage.flush;stage.fsync;stage.chown(0,0);stage.chmod(0644)
     receipt={'schema'=>2,'phase'=>'pending','version'=>v,'sha256'=>digest,'created'=>created,
              'scopes'=>scopes,'previous_sha256'=>u[:sha],'previous_inventory'=>expected}
     write_receipt(stage.path,receipt)
     checked=validate_file(stage.path,v,false,'stage');raise 'native_validator_rejected_staged_package' unless checked && checked['ifunit']==units.size && sha(File.binread(stage.path))==digest
     raise 'input_changed' unless inventory.last==expected
     File.link(stage.path,p);published=true
     admitted=validate_file(p,v,false,'published')
     raise 'published_package_not_admitted' unless admitted && admitted==checked
     state=inventory
     raise 'new_package_not_effective' unless state[1][:sha]==digest && state[2][:sha]==digest && scopes.all?{|g|status(state,g)=='present' && !state[4].key?(APPROVED[g]['uuid'])}
     row_result('installed',p,v,units.size,units,scopes,digest)
     complete=true
   ensure
     if published && !complete && stage && exists(p) && File.identical?(stage.path,p);File.unlink(p);end
     if stage;path=stage.path;stage.close;File.unlink(path) if exists(path);end
     cleanup(created) unless complete
   end
 end
end
if __FILE__==$PROGRAM_NAME
 begin
  run_transaction(ARGV)
 rescue => e
  warn 'GG_HAO_ERROR='+ (e.message.match?(/\A[a-zA-Z0-9_]+\z/) ? e.message : e.class.name)
  exit 2
 end
end
