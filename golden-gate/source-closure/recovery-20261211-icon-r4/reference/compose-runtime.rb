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
    'weather-current' => ['e87ba82e89d6375fa93b64bde904a68d', '3ee79384107ee0debe61772a0d748936e01f6473bcef0f85bc8e768b23fc6fec'],
    'iconservices-isprocessisroot' => ['15dc9cbdcb4b30b793ccc84ba08e6184', '49924c20d69a9ca4dd45eac1041183f5c54287909e489e22d44e2f04d9a515b9']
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
