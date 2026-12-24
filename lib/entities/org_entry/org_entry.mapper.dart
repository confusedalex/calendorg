// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'org_entry.dart';

class OrgEntryMapper extends ClassMapperBase<OrgEntry> {
  OrgEntryMapper._();

  static OrgEntryMapper? _instance;
  static OrgEntryMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OrgEntryMapper._());
      MapperContainer.globals.useAll([OrgTimestampMapper()]);
      OrgTextRangeMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'OrgEntry';

  static String _$filePath(OrgEntry v) => v.filePath;
  static const Field<OrgEntry, String> _f$filePath = Field(
    'filePath',
    _$filePath,
  );
  static String _$fileHash(OrgEntry v) => v.fileHash;
  static const Field<OrgEntry, String> _f$fileHash = Field(
    'fileHash',
    _$fileHash,
  );
  static String? _$todoKeyword(OrgEntry v) => v.todoKeyword;
  static const Field<OrgEntry, String> _f$todoKeyword = Field(
    'todoKeyword',
    _$todoKeyword,
  );
  static String _$title(OrgEntry v) => v.title;
  static const Field<OrgEntry, String> _f$title = Field('title', _$title);
  static List<String> _$tags(OrgEntry v) => v.tags;
  static const Field<OrgEntry, List<String>> _f$tags = Field('tags', _$tags);
  static List<OrgTimestamp> _$timestamps(OrgEntry v) => v.timestamps;
  static const Field<OrgEntry, List<OrgTimestamp>> _f$timestamps = Field(
    'timestamps',
    _$timestamps,
  );
  static OrgTimestamp? _$scheduled(OrgEntry v) => v.scheduled;
  static const Field<OrgEntry, OrgTimestamp> _f$scheduled = Field(
    'scheduled',
    _$scheduled,
    opt: true,
  );
  static OrgTimestamp? _$deadline(OrgEntry v) => v.deadline;
  static const Field<OrgEntry, OrgTimestamp> _f$deadline = Field(
    'deadline',
    _$deadline,
    opt: true,
  );
  static OrgTextRange _$titleRange(OrgEntry v) => v.titleRange;
  static const Field<OrgEntry, OrgTextRange> _f$titleRange = Field(
    'titleRange',
    _$titleRange,
  );
  static List<OrgTextRange> _$timestampRanges(OrgEntry v) => v.timestampRanges;
  static const Field<OrgEntry, List<OrgTextRange>> _f$timestampRanges = Field(
    'timestampRanges',
    _$timestampRanges,
  );
  static List<DateTime>? _$habitDoneDates(OrgEntry v) => v.habitDoneDates;
  static const Field<OrgEntry, List<DateTime>> _f$habitDoneDates = Field(
    'habitDoneDates',
    _$habitDoneDates,
    opt: true,
  );

  @override
  final MappableFields<OrgEntry> fields = const {
    #filePath: _f$filePath,
    #fileHash: _f$fileHash,
    #todoKeyword: _f$todoKeyword,
    #title: _f$title,
    #tags: _f$tags,
    #timestamps: _f$timestamps,
    #scheduled: _f$scheduled,
    #deadline: _f$deadline,
    #titleRange: _f$titleRange,
    #timestampRanges: _f$timestampRanges,
    #habitDoneDates: _f$habitDoneDates,
  };

  static OrgEntry _instantiate(DecodingData data) {
    return OrgEntry(
      filePath: data.dec(_f$filePath),
      fileHash: data.dec(_f$fileHash),
      todoKeyword: data.dec(_f$todoKeyword),
      title: data.dec(_f$title),
      tags: data.dec(_f$tags),
      timestamps: data.dec(_f$timestamps),
      scheduled: data.dec(_f$scheduled),
      deadline: data.dec(_f$deadline),
      titleRange: data.dec(_f$titleRange),
      timestampRanges: data.dec(_f$timestampRanges),
      habitDoneDates: data.dec(_f$habitDoneDates),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static OrgEntry fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<OrgEntry>(map);
  }

  static OrgEntry fromJson(String json) {
    return ensureInitialized().decodeJson<OrgEntry>(json);
  }
}

mixin OrgEntryMappable {
  String toJson() {
    return OrgEntryMapper.ensureInitialized().encodeJson<OrgEntry>(
      this as OrgEntry,
    );
  }

  Map<String, dynamic> toMap() {
    return OrgEntryMapper.ensureInitialized().encodeMap<OrgEntry>(
      this as OrgEntry,
    );
  }

  OrgEntryCopyWith<OrgEntry, OrgEntry, OrgEntry> get copyWith =>
      _OrgEntryCopyWithImpl<OrgEntry, OrgEntry>(
        this as OrgEntry,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return OrgEntryMapper.ensureInitialized().stringifyValue(this as OrgEntry);
  }

  @override
  bool operator ==(Object other) {
    return OrgEntryMapper.ensureInitialized().equalsValue(
      this as OrgEntry,
      other,
    );
  }

  @override
  int get hashCode {
    return OrgEntryMapper.ensureInitialized().hashValue(this as OrgEntry);
  }
}

extension OrgEntryValueCopy<$R, $Out> on ObjectCopyWith<$R, OrgEntry, $Out> {
  OrgEntryCopyWith<$R, OrgEntry, $Out> get $asOrgEntry =>
      $base.as((v, t, t2) => _OrgEntryCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class OrgEntryCopyWith<$R, $In extends OrgEntry, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get tags;
  ListCopyWith<$R, OrgTimestamp, ObjectCopyWith<$R, OrgTimestamp, OrgTimestamp>>
  get timestamps;
  OrgTextRangeCopyWith<$R, OrgTextRange, OrgTextRange> get titleRange;
  ListCopyWith<
    $R,
    OrgTextRange,
    OrgTextRangeCopyWith<$R, OrgTextRange, OrgTextRange>
  >
  get timestampRanges;
  ListCopyWith<$R, DateTime, ObjectCopyWith<$R, DateTime, DateTime>>?
  get habitDoneDates;
  $R call({
    String? filePath,
    String? fileHash,
    String? todoKeyword,
    String? title,
    List<String>? tags,
    List<OrgTimestamp>? timestamps,
    OrgTimestamp? scheduled,
    OrgTimestamp? deadline,
    OrgTextRange? titleRange,
    List<OrgTextRange>? timestampRanges,
    List<DateTime>? habitDoneDates,
  });
  OrgEntryCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _OrgEntryCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, OrgEntry, $Out>
    implements OrgEntryCopyWith<$R, OrgEntry, $Out> {
  _OrgEntryCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<OrgEntry> $mapper =
      OrgEntryMapper.ensureInitialized();
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get tags =>
      ListCopyWith(
        $value.tags,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(tags: v),
      );
  @override
  ListCopyWith<$R, OrgTimestamp, ObjectCopyWith<$R, OrgTimestamp, OrgTimestamp>>
  get timestamps => ListCopyWith(
    $value.timestamps,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(timestamps: v),
  );
  @override
  OrgTextRangeCopyWith<$R, OrgTextRange, OrgTextRange> get titleRange =>
      $value.titleRange.copyWith.$chain((v) => call(titleRange: v));
  @override
  ListCopyWith<
    $R,
    OrgTextRange,
    OrgTextRangeCopyWith<$R, OrgTextRange, OrgTextRange>
  >
  get timestampRanges => ListCopyWith(
    $value.timestampRanges,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(timestampRanges: v),
  );
  @override
  ListCopyWith<$R, DateTime, ObjectCopyWith<$R, DateTime, DateTime>>?
  get habitDoneDates => $value.habitDoneDates != null
      ? ListCopyWith(
          $value.habitDoneDates!,
          (v, t) => ObjectCopyWith(v, $identity, t),
          (v) => call(habitDoneDates: v),
        )
      : null;
  @override
  $R call({
    String? filePath,
    String? fileHash,
    Object? todoKeyword = $none,
    String? title,
    List<String>? tags,
    List<OrgTimestamp>? timestamps,
    Object? scheduled = $none,
    Object? deadline = $none,
    OrgTextRange? titleRange,
    List<OrgTextRange>? timestampRanges,
    Object? habitDoneDates = $none,
  }) => $apply(
    FieldCopyWithData({
      if (filePath != null) #filePath: filePath,
      if (fileHash != null) #fileHash: fileHash,
      if (todoKeyword != $none) #todoKeyword: todoKeyword,
      if (title != null) #title: title,
      if (tags != null) #tags: tags,
      if (timestamps != null) #timestamps: timestamps,
      if (scheduled != $none) #scheduled: scheduled,
      if (deadline != $none) #deadline: deadline,
      if (titleRange != null) #titleRange: titleRange,
      if (timestampRanges != null) #timestampRanges: timestampRanges,
      if (habitDoneDates != $none) #habitDoneDates: habitDoneDates,
    }),
  );
  @override
  OrgEntry $make(CopyWithData data) => OrgEntry(
    filePath: data.get(#filePath, or: $value.filePath),
    fileHash: data.get(#fileHash, or: $value.fileHash),
    todoKeyword: data.get(#todoKeyword, or: $value.todoKeyword),
    title: data.get(#title, or: $value.title),
    tags: data.get(#tags, or: $value.tags),
    timestamps: data.get(#timestamps, or: $value.timestamps),
    scheduled: data.get(#scheduled, or: $value.scheduled),
    deadline: data.get(#deadline, or: $value.deadline),
    titleRange: data.get(#titleRange, or: $value.titleRange),
    timestampRanges: data.get(#timestampRanges, or: $value.timestampRanges),
    habitDoneDates: data.get(#habitDoneDates, or: $value.habitDoneDates),
  );

  @override
  OrgEntryCopyWith<$R2, OrgEntry, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _OrgEntryCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class OrgTextRangeMapper extends ClassMapperBase<OrgTextRange> {
  OrgTextRangeMapper._();

  static OrgTextRangeMapper? _instance;
  static OrgTextRangeMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OrgTextRangeMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'OrgTextRange';

  static int _$start(OrgTextRange v) => v.start;
  static const Field<OrgTextRange, int> _f$start = Field('start', _$start);
  static int _$end(OrgTextRange v) => v.end;
  static const Field<OrgTextRange, int> _f$end = Field('end', _$end);

  @override
  final MappableFields<OrgTextRange> fields = const {
    #start: _f$start,
    #end: _f$end,
  };

  static OrgTextRange _instantiate(DecodingData data) {
    return OrgTextRange(data.dec(_f$start), data.dec(_f$end));
  }

  @override
  final Function instantiate = _instantiate;

  static OrgTextRange fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<OrgTextRange>(map);
  }

  static OrgTextRange fromJson(String json) {
    return ensureInitialized().decodeJson<OrgTextRange>(json);
  }
}

mixin OrgTextRangeMappable {
  String toJson() {
    return OrgTextRangeMapper.ensureInitialized().encodeJson<OrgTextRange>(
      this as OrgTextRange,
    );
  }

  Map<String, dynamic> toMap() {
    return OrgTextRangeMapper.ensureInitialized().encodeMap<OrgTextRange>(
      this as OrgTextRange,
    );
  }

  OrgTextRangeCopyWith<OrgTextRange, OrgTextRange, OrgTextRange> get copyWith =>
      _OrgTextRangeCopyWithImpl<OrgTextRange, OrgTextRange>(
        this as OrgTextRange,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return OrgTextRangeMapper.ensureInitialized().stringifyValue(
      this as OrgTextRange,
    );
  }

  @override
  bool operator ==(Object other) {
    return OrgTextRangeMapper.ensureInitialized().equalsValue(
      this as OrgTextRange,
      other,
    );
  }

  @override
  int get hashCode {
    return OrgTextRangeMapper.ensureInitialized().hashValue(
      this as OrgTextRange,
    );
  }
}

extension OrgTextRangeValueCopy<$R, $Out>
    on ObjectCopyWith<$R, OrgTextRange, $Out> {
  OrgTextRangeCopyWith<$R, OrgTextRange, $Out> get $asOrgTextRange =>
      $base.as((v, t, t2) => _OrgTextRangeCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class OrgTextRangeCopyWith<$R, $In extends OrgTextRange, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({int? start, int? end});
  OrgTextRangeCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _OrgTextRangeCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, OrgTextRange, $Out>
    implements OrgTextRangeCopyWith<$R, OrgTextRange, $Out> {
  _OrgTextRangeCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<OrgTextRange> $mapper =
      OrgTextRangeMapper.ensureInitialized();
  @override
  $R call({int? start, int? end}) => $apply(
    FieldCopyWithData({
      if (start != null) #start: start,
      if (end != null) #end: end,
    }),
  );
  @override
  OrgTextRange $make(CopyWithData data) => OrgTextRange(
    data.get(#start, or: $value.start),
    data.get(#end, or: $value.end),
  );

  @override
  OrgTextRangeCopyWith<$R2, OrgTextRange, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _OrgTextRangeCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

