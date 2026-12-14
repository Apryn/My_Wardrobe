// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, ProfileRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _googleSubjectMeta =
      const VerificationMeta('googleSubject');
  @override
  late final GeneratedColumn<String> googleSubject = GeneratedColumn<String>(
      'google_subject', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _displayNameMeta =
      const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
      'display_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _avatarUrlMeta =
      const VerificationMeta('avatarUrl');
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
      'avatar_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        googleSubject,
        email,
        displayName,
        avatarUrl,
        version,
        syncState,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(Insertable<ProfileRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('google_subject')) {
      context.handle(
          _googleSubjectMeta,
          googleSubject.isAcceptableOrUnknown(
              data['google_subject']!, _googleSubjectMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
          _displayNameMeta,
          displayName.isAcceptableOrUnknown(
              data['display_name']!, _displayNameMeta));
    }
    if (data.containsKey('avatar_url')) {
      context.handle(_avatarUrlMeta,
          avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      googleSubject: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}google_subject']),
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      displayName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}display_name']),
      avatarUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}avatar_url']),
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class ProfileRecord extends DataClass implements Insertable<ProfileRecord> {
  final String id;
  final String? googleSubject;
  final String email;
  final String? displayName;
  final String? avatarUrl;
  final int version;
  final String syncState;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const ProfileRecord(
      {required this.id,
      this.googleSubject,
      required this.email,
      this.displayName,
      this.avatarUrl,
      required this.version,
      required this.syncState,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || googleSubject != null) {
      map['google_subject'] = Variable<String>(googleSubject);
    }
    map['email'] = Variable<String>(email);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    map['version'] = Variable<int>(version);
    map['sync_state'] = Variable<String>(syncState);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      googleSubject: googleSubject == null && nullToAbsent
          ? const Value.absent()
          : Value(googleSubject),
      email: Value(email),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      version: Value(version),
      syncState: Value(syncState),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ProfileRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRecord(
      id: serializer.fromJson<String>(json['id']),
      googleSubject: serializer.fromJson<String?>(json['googleSubject']),
      email: serializer.fromJson<String>(json['email']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      version: serializer.fromJson<int>(json['version']),
      syncState: serializer.fromJson<String>(json['syncState']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'googleSubject': serializer.toJson<String?>(googleSubject),
      'email': serializer.toJson<String>(email),
      'displayName': serializer.toJson<String?>(displayName),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'version': serializer.toJson<int>(version),
      'syncState': serializer.toJson<String>(syncState),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  ProfileRecord copyWith(
          {String? id,
          Value<String?> googleSubject = const Value.absent(),
          String? email,
          Value<String?> displayName = const Value.absent(),
          Value<String?> avatarUrl = const Value.absent(),
          int? version,
          String? syncState,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      ProfileRecord(
        id: id ?? this.id,
        googleSubject:
            googleSubject.present ? googleSubject.value : this.googleSubject,
        email: email ?? this.email,
        displayName: displayName.present ? displayName.value : this.displayName,
        avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
        version: version ?? this.version,
        syncState: syncState ?? this.syncState,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  ProfileRecord copyWithCompanion(ProfilesCompanion data) {
    return ProfileRecord(
      id: data.id.present ? data.id.value : this.id,
      googleSubject: data.googleSubject.present
          ? data.googleSubject.value
          : this.googleSubject,
      email: data.email.present ? data.email.value : this.email,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      version: data.version.present ? data.version.value : this.version,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRecord(')
          ..write('id: $id, ')
          ..write('googleSubject: $googleSubject, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, googleSubject, email, displayName,
      avatarUrl, version, syncState, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRecord &&
          other.id == this.id &&
          other.googleSubject == this.googleSubject &&
          other.email == this.email &&
          other.displayName == this.displayName &&
          other.avatarUrl == this.avatarUrl &&
          other.version == this.version &&
          other.syncState == this.syncState &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRecord> {
  final Value<String> id;
  final Value<String?> googleSubject;
  final Value<String> email;
  final Value<String?> displayName;
  final Value<String?> avatarUrl;
  final Value<int> version;
  final Value<String> syncState;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.googleSubject = const Value.absent(),
    this.email = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    this.googleSubject = const Value.absent(),
    required String email,
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        email = Value(email);
  static Insertable<ProfileRecord> custom({
    Expression<String>? id,
    Expression<String>? googleSubject,
    Expression<String>? email,
    Expression<String>? displayName,
    Expression<String>? avatarUrl,
    Expression<int>? version,
    Expression<String>? syncState,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (googleSubject != null) 'google_subject': googleSubject,
      if (email != null) 'email': email,
      if (displayName != null) 'display_name': displayName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (version != null) 'version': version,
      if (syncState != null) 'sync_state': syncState,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith(
      {Value<String>? id,
      Value<String?>? googleSubject,
      Value<String>? email,
      Value<String?>? displayName,
      Value<String?>? avatarUrl,
      Value<int>? version,
      Value<String>? syncState,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return ProfilesCompanion(
      id: id ?? this.id,
      googleSubject: googleSubject ?? this.googleSubject,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      version: version ?? this.version,
      syncState: syncState ?? this.syncState,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (googleSubject.present) {
      map['google_subject'] = Variable<String>(googleSubject.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('googleSubject: $googleSubject, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocationsTable extends Locations
    with TableInfo<$LocationsTable, LocationRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        description,
        sortOrder,
        version,
        syncState,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'locations';
  @override
  VerificationContext validateIntegrity(Insertable<LocationRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocationRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocationRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocationsTable createAlias(String alias) {
    return $LocationsTable(attachedDatabase, alias);
  }
}

class LocationRecord extends DataClass implements Insertable<LocationRecord> {
  final String id;
  final String name;
  final String? description;
  final int sortOrder;
  final int version;
  final String syncState;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocationRecord(
      {required this.id,
      required this.name,
      this.description,
      required this.sortOrder,
      required this.version,
      required this.syncState,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['version'] = Variable<int>(version);
    map['sync_state'] = Variable<String>(syncState);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocationsCompanion toCompanion(bool nullToAbsent) {
    return LocationsCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      sortOrder: Value(sortOrder),
      version: Value(version),
      syncState: Value(syncState),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocationRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocationRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      version: serializer.fromJson<int>(json['version']),
      syncState: serializer.fromJson<String>(json['syncState']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'version': serializer.toJson<int>(version),
      'syncState': serializer.toJson<String>(syncState),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocationRecord copyWith(
          {String? id,
          String? name,
          Value<String?> description = const Value.absent(),
          int? sortOrder,
          int? version,
          String? syncState,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocationRecord(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description.present ? description.value : this.description,
        sortOrder: sortOrder ?? this.sortOrder,
        version: version ?? this.version,
        syncState: syncState ?? this.syncState,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocationRecord copyWithCompanion(LocationsCompanion data) {
    return LocationRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description:
          data.description.present ? data.description.value : this.description,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      version: data.version.present ? data.version.value : this.version,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocationRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, description, sortOrder, version,
      syncState, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocationRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.sortOrder == this.sortOrder &&
          other.version == this.version &&
          other.syncState == this.syncState &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocationsCompanion extends UpdateCompanion<LocationRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<int> sortOrder;
  final Value<int> version;
  final Value<String> syncState;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocationsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocationsCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name);
  static Insertable<LocationRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? sortOrder,
    Expression<int>? version,
    Expression<String>? syncState,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (version != null) 'version': version,
      if (syncState != null) 'sync_state': syncState,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocationsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? description,
      Value<int>? sortOrder,
      Value<int>? version,
      Value<String>? syncState,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocationsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sortOrder: sortOrder ?? this.sortOrder,
      version: version ?? this.version,
      syncState: syncState ?? this.syncState,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocationsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _iconNameMeta =
      const VerificationMeta('iconName');
  @override
  late final GeneratedColumn<String> iconName = GeneratedColumn<String>(
      'icon_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isSystemMeta =
      const VerificationMeta('isSystem');
  @override
  late final GeneratedColumn<bool> isSystem = GeneratedColumn<bool>(
      'is_system', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_system" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        iconName,
        sortOrder,
        isSystem,
        version,
        syncState,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(Insertable<CategoryRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon_name')) {
      context.handle(_iconNameMeta,
          iconName.isAcceptableOrUnknown(data['icon_name']!, _iconNameMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('is_system')) {
      context.handle(_isSystemMeta,
          isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      iconName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon_name']),
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      isSystem: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_system'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class CategoryRecord extends DataClass implements Insertable<CategoryRecord> {
  final String id;
  final String name;
  final String? iconName;
  final int sortOrder;
  final bool isSystem;
  final int version;
  final String syncState;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const CategoryRecord(
      {required this.id,
      required this.name,
      this.iconName,
      required this.sortOrder,
      required this.isSystem,
      required this.version,
      required this.syncState,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || iconName != null) {
      map['icon_name'] = Variable<String>(iconName);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_system'] = Variable<bool>(isSystem);
    map['version'] = Variable<int>(version);
    map['sync_state'] = Variable<String>(syncState);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      iconName: iconName == null && nullToAbsent
          ? const Value.absent()
          : Value(iconName),
      sortOrder: Value(sortOrder),
      isSystem: Value(isSystem),
      version: Value(version),
      syncState: Value(syncState),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory CategoryRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      iconName: serializer.fromJson<String?>(json['iconName']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isSystem: serializer.fromJson<bool>(json['isSystem']),
      version: serializer.fromJson<int>(json['version']),
      syncState: serializer.fromJson<String>(json['syncState']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'iconName': serializer.toJson<String?>(iconName),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isSystem': serializer.toJson<bool>(isSystem),
      'version': serializer.toJson<int>(version),
      'syncState': serializer.toJson<String>(syncState),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  CategoryRecord copyWith(
          {String? id,
          String? name,
          Value<String?> iconName = const Value.absent(),
          int? sortOrder,
          bool? isSystem,
          int? version,
          String? syncState,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      CategoryRecord(
        id: id ?? this.id,
        name: name ?? this.name,
        iconName: iconName.present ? iconName.value : this.iconName,
        sortOrder: sortOrder ?? this.sortOrder,
        isSystem: isSystem ?? this.isSystem,
        version: version ?? this.version,
        syncState: syncState ?? this.syncState,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  CategoryRecord copyWithCompanion(CategoriesCompanion data) {
    return CategoryRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      iconName: data.iconName.present ? data.iconName.value : this.iconName,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
      version: data.version.present ? data.version.value : this.version,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconName: $iconName, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isSystem: $isSystem, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, iconName, sortOrder, isSystem,
      version, syncState, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.iconName == this.iconName &&
          other.sortOrder == this.sortOrder &&
          other.isSystem == this.isSystem &&
          other.version == this.version &&
          other.syncState == this.syncState &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> iconName;
  final Value<int> sortOrder;
  final Value<bool> isSystem;
  final Value<int> version;
  final Value<String> syncState;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.iconName = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    this.iconName = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name);
  static Insertable<CategoryRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? iconName,
    Expression<int>? sortOrder,
    Expression<bool>? isSystem,
    Expression<int>? version,
    Expression<String>? syncState,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (iconName != null) 'icon_name': iconName,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isSystem != null) 'is_system': isSystem,
      if (version != null) 'version': version,
      if (syncState != null) 'sync_state': syncState,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? iconName,
      Value<int>? sortOrder,
      Value<bool>? isSystem,
      Value<int>? version,
      Value<String>? syncState,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      sortOrder: sortOrder ?? this.sortOrder,
      isSystem: isSystem ?? this.isSystem,
      version: version ?? this.version,
      syncState: syncState ?? this.syncState,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (iconName.present) {
      map['icon_name'] = Variable<String>(iconName.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<bool>(isSystem.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconName: $iconName, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isSystem: $isSystem, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ColorsTableTable extends ColorsTable
    with TableInfo<$ColorsTableTable, ColorRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ColorsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _hexCodeMeta =
      const VerificationMeta('hexCode');
  @override
  late final GeneratedColumn<String> hexCode = GeneratedColumn<String>(
      'hex_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isSystemMeta =
      const VerificationMeta('isSystem');
  @override
  late final GeneratedColumn<bool> isSystem = GeneratedColumn<bool>(
      'is_system', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_system" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        hexCode,
        sortOrder,
        isSystem,
        version,
        syncState,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'colors';
  @override
  VerificationContext validateIntegrity(Insertable<ColorRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('hex_code')) {
      context.handle(_hexCodeMeta,
          hexCode.isAcceptableOrUnknown(data['hex_code']!, _hexCodeMeta));
    } else if (isInserting) {
      context.missing(_hexCodeMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('is_system')) {
      context.handle(_isSystemMeta,
          isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ColorRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ColorRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      hexCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hex_code'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      isSystem: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_system'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $ColorsTableTable createAlias(String alias) {
    return $ColorsTableTable(attachedDatabase, alias);
  }
}

class ColorRecord extends DataClass implements Insertable<ColorRecord> {
  final String id;
  final String name;
  final String hexCode;
  final int sortOrder;
  final bool isSystem;
  final int version;
  final String syncState;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const ColorRecord(
      {required this.id,
      required this.name,
      required this.hexCode,
      required this.sortOrder,
      required this.isSystem,
      required this.version,
      required this.syncState,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['hex_code'] = Variable<String>(hexCode);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_system'] = Variable<bool>(isSystem);
    map['version'] = Variable<int>(version);
    map['sync_state'] = Variable<String>(syncState);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ColorsTableCompanion toCompanion(bool nullToAbsent) {
    return ColorsTableCompanion(
      id: Value(id),
      name: Value(name),
      hexCode: Value(hexCode),
      sortOrder: Value(sortOrder),
      isSystem: Value(isSystem),
      version: Value(version),
      syncState: Value(syncState),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ColorRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ColorRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      hexCode: serializer.fromJson<String>(json['hexCode']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isSystem: serializer.fromJson<bool>(json['isSystem']),
      version: serializer.fromJson<int>(json['version']),
      syncState: serializer.fromJson<String>(json['syncState']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'hexCode': serializer.toJson<String>(hexCode),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isSystem': serializer.toJson<bool>(isSystem),
      'version': serializer.toJson<int>(version),
      'syncState': serializer.toJson<String>(syncState),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  ColorRecord copyWith(
          {String? id,
          String? name,
          String? hexCode,
          int? sortOrder,
          bool? isSystem,
          int? version,
          String? syncState,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      ColorRecord(
        id: id ?? this.id,
        name: name ?? this.name,
        hexCode: hexCode ?? this.hexCode,
        sortOrder: sortOrder ?? this.sortOrder,
        isSystem: isSystem ?? this.isSystem,
        version: version ?? this.version,
        syncState: syncState ?? this.syncState,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  ColorRecord copyWithCompanion(ColorsTableCompanion data) {
    return ColorRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      hexCode: data.hexCode.present ? data.hexCode.value : this.hexCode,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
      version: data.version.present ? data.version.value : this.version,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ColorRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('hexCode: $hexCode, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isSystem: $isSystem, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, hexCode, sortOrder, isSystem,
      version, syncState, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ColorRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.hexCode == this.hexCode &&
          other.sortOrder == this.sortOrder &&
          other.isSystem == this.isSystem &&
          other.version == this.version &&
          other.syncState == this.syncState &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ColorsTableCompanion extends UpdateCompanion<ColorRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> hexCode;
  final Value<int> sortOrder;
  final Value<bool> isSystem;
  final Value<int> version;
  final Value<String> syncState;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ColorsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.hexCode = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ColorsTableCompanion.insert({
    required String id,
    required String name,
    required String hexCode,
    this.sortOrder = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        hexCode = Value(hexCode);
  static Insertable<ColorRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? hexCode,
    Expression<int>? sortOrder,
    Expression<bool>? isSystem,
    Expression<int>? version,
    Expression<String>? syncState,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (hexCode != null) 'hex_code': hexCode,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isSystem != null) 'is_system': isSystem,
      if (version != null) 'version': version,
      if (syncState != null) 'sync_state': syncState,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ColorsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? hexCode,
      Value<int>? sortOrder,
      Value<bool>? isSystem,
      Value<int>? version,
      Value<String>? syncState,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return ColorsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      hexCode: hexCode ?? this.hexCode,
      sortOrder: sortOrder ?? this.sortOrder,
      isSystem: isSystem ?? this.isSystem,
      version: version ?? this.version,
      syncState: syncState ?? this.syncState,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (hexCode.present) {
      map['hex_code'] = Variable<String>(hexCode.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<bool>(isSystem.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ColorsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('hexCode: $hexCode, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isSystem: $isSystem, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClothingItemsTable extends ClothingItems
    with TableInfo<$ClothingItemsTable, ClothingItemRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClothingItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
      'brand', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<String> size = GeneratedColumn<String>(
      'size', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _locationIdMeta =
      const VerificationMeta('locationId');
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
      'location_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _primaryColorIdMeta =
      const VerificationMeta('primaryColorId');
  @override
  late final GeneratedColumn<String> primaryColorId = GeneratedColumn<String>(
      'primary_color_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _primaryMediaIdMeta =
      const VerificationMeta('primaryMediaId');
  @override
  late final GeneratedColumn<String> primaryMediaId = GeneratedColumn<String>(
      'primary_media_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('available'));
  static const VerificationMeta _purchaseDateMeta =
      const VerificationMeta('purchaseDate');
  @override
  late final GeneratedColumn<DateTime> purchaseDate = GeneratedColumn<DateTime>(
      'purchase_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _isFavoriteMeta =
      const VerificationMeta('isFavorite');
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
      'is_favorite', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_favorite" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _wearCountMeta =
      const VerificationMeta('wearCount');
  @override
  late final GeneratedColumn<int> wearCount = GeneratedColumn<int>(
      'wear_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        brand,
        size,
        notes,
        categoryId,
        locationId,
        primaryColorId,
        primaryMediaId,
        status,
        purchaseDate,
        isFavorite,
        wearCount,
        version,
        syncState,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clothing_items';
  @override
  VerificationContext validateIntegrity(Insertable<ClothingItemRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
          _brandMeta, brand.isAcceptableOrUnknown(data['brand']!, _brandMeta));
    }
    if (data.containsKey('size')) {
      context.handle(
          _sizeMeta, size.isAcceptableOrUnknown(data['size']!, _sizeMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('location_id')) {
      context.handle(
          _locationIdMeta,
          locationId.isAcceptableOrUnknown(
              data['location_id']!, _locationIdMeta));
    }
    if (data.containsKey('primary_color_id')) {
      context.handle(
          _primaryColorIdMeta,
          primaryColorId.isAcceptableOrUnknown(
              data['primary_color_id']!, _primaryColorIdMeta));
    }
    if (data.containsKey('primary_media_id')) {
      context.handle(
          _primaryMediaIdMeta,
          primaryMediaId.isAcceptableOrUnknown(
              data['primary_media_id']!, _primaryMediaIdMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
          _purchaseDateMeta,
          purchaseDate.isAcceptableOrUnknown(
              data['purchase_date']!, _purchaseDateMeta));
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
          _isFavoriteMeta,
          isFavorite.isAcceptableOrUnknown(
              data['is_favorite']!, _isFavoriteMeta));
    }
    if (data.containsKey('wear_count')) {
      context.handle(_wearCountMeta,
          wearCount.isAcceptableOrUnknown(data['wear_count']!, _wearCountMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClothingItemRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClothingItemRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      brand: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}brand']),
      size: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}size']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id']),
      locationId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}location_id']),
      primaryColorId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}primary_color_id']),
      primaryMediaId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}primary_media_id']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      purchaseDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}purchase_date']),
      isFavorite: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_favorite'])!,
      wearCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}wear_count'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $ClothingItemsTable createAlias(String alias) {
    return $ClothingItemsTable(attachedDatabase, alias);
  }
}

class ClothingItemRecord extends DataClass
    implements Insertable<ClothingItemRecord> {
  final String id;
  final String name;
  final String? brand;
  final String? size;
  final String? notes;
  final String? categoryId;
  final String? locationId;
  final String? primaryColorId;
  final String? primaryMediaId;
  final String status;
  final DateTime? purchaseDate;
  final bool isFavorite;
  final int wearCount;
  final int version;
  final String syncState;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const ClothingItemRecord(
      {required this.id,
      required this.name,
      this.brand,
      this.size,
      this.notes,
      this.categoryId,
      this.locationId,
      this.primaryColorId,
      this.primaryMediaId,
      required this.status,
      this.purchaseDate,
      required this.isFavorite,
      required this.wearCount,
      required this.version,
      required this.syncState,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || size != null) {
      map['size'] = Variable<String>(size);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || locationId != null) {
      map['location_id'] = Variable<String>(locationId);
    }
    if (!nullToAbsent || primaryColorId != null) {
      map['primary_color_id'] = Variable<String>(primaryColorId);
    }
    if (!nullToAbsent || primaryMediaId != null) {
      map['primary_media_id'] = Variable<String>(primaryMediaId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || purchaseDate != null) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['wear_count'] = Variable<int>(wearCount);
    map['version'] = Variable<int>(version);
    map['sync_state'] = Variable<String>(syncState);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ClothingItemsCompanion toCompanion(bool nullToAbsent) {
    return ClothingItemsCompanion(
      id: Value(id),
      name: Value(name),
      brand:
          brand == null && nullToAbsent ? const Value.absent() : Value(brand),
      size: size == null && nullToAbsent ? const Value.absent() : Value(size),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      locationId: locationId == null && nullToAbsent
          ? const Value.absent()
          : Value(locationId),
      primaryColorId: primaryColorId == null && nullToAbsent
          ? const Value.absent()
          : Value(primaryColorId),
      primaryMediaId: primaryMediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(primaryMediaId),
      status: Value(status),
      purchaseDate: purchaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseDate),
      isFavorite: Value(isFavorite),
      wearCount: Value(wearCount),
      version: Value(version),
      syncState: Value(syncState),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ClothingItemRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClothingItemRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      size: serializer.fromJson<String?>(json['size']),
      notes: serializer.fromJson<String?>(json['notes']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      locationId: serializer.fromJson<String?>(json['locationId']),
      primaryColorId: serializer.fromJson<String?>(json['primaryColorId']),
      primaryMediaId: serializer.fromJson<String?>(json['primaryMediaId']),
      status: serializer.fromJson<String>(json['status']),
      purchaseDate: serializer.fromJson<DateTime?>(json['purchaseDate']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      wearCount: serializer.fromJson<int>(json['wearCount']),
      version: serializer.fromJson<int>(json['version']),
      syncState: serializer.fromJson<String>(json['syncState']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'size': serializer.toJson<String?>(size),
      'notes': serializer.toJson<String?>(notes),
      'categoryId': serializer.toJson<String?>(categoryId),
      'locationId': serializer.toJson<String?>(locationId),
      'primaryColorId': serializer.toJson<String?>(primaryColorId),
      'primaryMediaId': serializer.toJson<String?>(primaryMediaId),
      'status': serializer.toJson<String>(status),
      'purchaseDate': serializer.toJson<DateTime?>(purchaseDate),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'wearCount': serializer.toJson<int>(wearCount),
      'version': serializer.toJson<int>(version),
      'syncState': serializer.toJson<String>(syncState),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  ClothingItemRecord copyWith(
          {String? id,
          String? name,
          Value<String?> brand = const Value.absent(),
          Value<String?> size = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<String?> categoryId = const Value.absent(),
          Value<String?> locationId = const Value.absent(),
          Value<String?> primaryColorId = const Value.absent(),
          Value<String?> primaryMediaId = const Value.absent(),
          String? status,
          Value<DateTime?> purchaseDate = const Value.absent(),
          bool? isFavorite,
          int? wearCount,
          int? version,
          String? syncState,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      ClothingItemRecord(
        id: id ?? this.id,
        name: name ?? this.name,
        brand: brand.present ? brand.value : this.brand,
        size: size.present ? size.value : this.size,
        notes: notes.present ? notes.value : this.notes,
        categoryId: categoryId.present ? categoryId.value : this.categoryId,
        locationId: locationId.present ? locationId.value : this.locationId,
        primaryColorId:
            primaryColorId.present ? primaryColorId.value : this.primaryColorId,
        primaryMediaId:
            primaryMediaId.present ? primaryMediaId.value : this.primaryMediaId,
        status: status ?? this.status,
        purchaseDate:
            purchaseDate.present ? purchaseDate.value : this.purchaseDate,
        isFavorite: isFavorite ?? this.isFavorite,
        wearCount: wearCount ?? this.wearCount,
        version: version ?? this.version,
        syncState: syncState ?? this.syncState,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  ClothingItemRecord copyWithCompanion(ClothingItemsCompanion data) {
    return ClothingItemRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      size: data.size.present ? data.size.value : this.size,
      notes: data.notes.present ? data.notes.value : this.notes,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      locationId:
          data.locationId.present ? data.locationId.value : this.locationId,
      primaryColorId: data.primaryColorId.present
          ? data.primaryColorId.value
          : this.primaryColorId,
      primaryMediaId: data.primaryMediaId.present
          ? data.primaryMediaId.value
          : this.primaryMediaId,
      status: data.status.present ? data.status.value : this.status,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      isFavorite:
          data.isFavorite.present ? data.isFavorite.value : this.isFavorite,
      wearCount: data.wearCount.present ? data.wearCount.value : this.wearCount,
      version: data.version.present ? data.version.value : this.version,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClothingItemRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('size: $size, ')
          ..write('notes: $notes, ')
          ..write('categoryId: $categoryId, ')
          ..write('locationId: $locationId, ')
          ..write('primaryColorId: $primaryColorId, ')
          ..write('primaryMediaId: $primaryMediaId, ')
          ..write('status: $status, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('wearCount: $wearCount, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      brand,
      size,
      notes,
      categoryId,
      locationId,
      primaryColorId,
      primaryMediaId,
      status,
      purchaseDate,
      isFavorite,
      wearCount,
      version,
      syncState,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClothingItemRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.size == this.size &&
          other.notes == this.notes &&
          other.categoryId == this.categoryId &&
          other.locationId == this.locationId &&
          other.primaryColorId == this.primaryColorId &&
          other.primaryMediaId == this.primaryMediaId &&
          other.status == this.status &&
          other.purchaseDate == this.purchaseDate &&
          other.isFavorite == this.isFavorite &&
          other.wearCount == this.wearCount &&
          other.version == this.version &&
          other.syncState == this.syncState &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ClothingItemsCompanion extends UpdateCompanion<ClothingItemRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> brand;
  final Value<String?> size;
  final Value<String?> notes;
  final Value<String?> categoryId;
  final Value<String?> locationId;
  final Value<String?> primaryColorId;
  final Value<String?> primaryMediaId;
  final Value<String> status;
  final Value<DateTime?> purchaseDate;
  final Value<bool> isFavorite;
  final Value<int> wearCount;
  final Value<int> version;
  final Value<String> syncState;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ClothingItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.size = const Value.absent(),
    this.notes = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.primaryColorId = const Value.absent(),
    this.primaryMediaId = const Value.absent(),
    this.status = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.wearCount = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClothingItemsCompanion.insert({
    required String id,
    required String name,
    this.brand = const Value.absent(),
    this.size = const Value.absent(),
    this.notes = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.primaryColorId = const Value.absent(),
    this.primaryMediaId = const Value.absent(),
    this.status = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.wearCount = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name);
  static Insertable<ClothingItemRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? size,
    Expression<String>? notes,
    Expression<String>? categoryId,
    Expression<String>? locationId,
    Expression<String>? primaryColorId,
    Expression<String>? primaryMediaId,
    Expression<String>? status,
    Expression<DateTime>? purchaseDate,
    Expression<bool>? isFavorite,
    Expression<int>? wearCount,
    Expression<int>? version,
    Expression<String>? syncState,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (size != null) 'size': size,
      if (notes != null) 'notes': notes,
      if (categoryId != null) 'category_id': categoryId,
      if (locationId != null) 'location_id': locationId,
      if (primaryColorId != null) 'primary_color_id': primaryColorId,
      if (primaryMediaId != null) 'primary_media_id': primaryMediaId,
      if (status != null) 'status': status,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (wearCount != null) 'wear_count': wearCount,
      if (version != null) 'version': version,
      if (syncState != null) 'sync_state': syncState,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClothingItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? brand,
      Value<String?>? size,
      Value<String?>? notes,
      Value<String?>? categoryId,
      Value<String?>? locationId,
      Value<String?>? primaryColorId,
      Value<String?>? primaryMediaId,
      Value<String>? status,
      Value<DateTime?>? purchaseDate,
      Value<bool>? isFavorite,
      Value<int>? wearCount,
      Value<int>? version,
      Value<String>? syncState,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return ClothingItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      size: size ?? this.size,
      notes: notes ?? this.notes,
      categoryId: categoryId ?? this.categoryId,
      locationId: locationId ?? this.locationId,
      primaryColorId: primaryColorId ?? this.primaryColorId,
      primaryMediaId: primaryMediaId ?? this.primaryMediaId,
      status: status ?? this.status,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      isFavorite: isFavorite ?? this.isFavorite,
      wearCount: wearCount ?? this.wearCount,
      version: version ?? this.version,
      syncState: syncState ?? this.syncState,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (size.present) {
      map['size'] = Variable<String>(size.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (primaryColorId.present) {
      map['primary_color_id'] = Variable<String>(primaryColorId.value);
    }
    if (primaryMediaId.present) {
      map['primary_media_id'] = Variable<String>(primaryMediaId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (wearCount.present) {
      map['wear_count'] = Variable<int>(wearCount.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClothingItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('size: $size, ')
          ..write('notes: $notes, ')
          ..write('categoryId: $categoryId, ')
          ..write('locationId: $locationId, ')
          ..write('primaryColorId: $primaryColorId, ')
          ..write('primaryMediaId: $primaryMediaId, ')
          ..write('status: $status, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('wearCount: $wearCount, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMediaMetadataTable extends LocalMediaMetadata
    with TableInfo<$LocalMediaMetadataTable, LocalMediaMetadataRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMediaMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
      'item_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _localPathMeta =
      const VerificationMeta('localPath');
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
      'local_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _thumbnailPathMeta =
      const VerificationMeta('thumbnailPath');
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
      'thumbnail_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _remoteObjectKeyMeta =
      const VerificationMeta('remoteObjectKey');
  @override
  late final GeneratedColumn<String> remoteObjectKey = GeneratedColumn<String>(
      'remote_object_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _mimeTypeMeta =
      const VerificationMeta('mimeType');
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
      'mime_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _byteSizeMeta =
      const VerificationMeta('byteSize');
  @override
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
      'byte_size', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
      'width', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
      'height', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _checksumSha256Meta =
      const VerificationMeta('checksumSha256');
  @override
  late final GeneratedColumn<String> checksumSha256 = GeneratedColumn<String>(
      'checksum_sha256', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _uploadStateMeta =
      const VerificationMeta('uploadState');
  @override
  late final GeneratedColumn<String> uploadState = GeneratedColumn<String>(
      'upload_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isPrimaryMeta =
      const VerificationMeta('isPrimary');
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
      'is_primary', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_primary" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        itemId,
        localPath,
        thumbnailPath,
        remoteObjectKey,
        mimeType,
        byteSize,
        width,
        height,
        checksumSha256,
        uploadState,
        sortOrder,
        isPrimary,
        version,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_media_metadata';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalMediaMetadataRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(_itemIdMeta,
          itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta));
    }
    if (data.containsKey('local_path')) {
      context.handle(_localPathMeta,
          localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta));
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
          _thumbnailPathMeta,
          thumbnailPath.isAcceptableOrUnknown(
              data['thumbnail_path']!, _thumbnailPathMeta));
    }
    if (data.containsKey('remote_object_key')) {
      context.handle(
          _remoteObjectKeyMeta,
          remoteObjectKey.isAcceptableOrUnknown(
              data['remote_object_key']!, _remoteObjectKeyMeta));
    }
    if (data.containsKey('mime_type')) {
      context.handle(_mimeTypeMeta,
          mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta));
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('byte_size')) {
      context.handle(_byteSizeMeta,
          byteSize.isAcceptableOrUnknown(data['byte_size']!, _byteSizeMeta));
    } else if (isInserting) {
      context.missing(_byteSizeMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
          _widthMeta, width.isAcceptableOrUnknown(data['width']!, _widthMeta));
    }
    if (data.containsKey('height')) {
      context.handle(_heightMeta,
          height.isAcceptableOrUnknown(data['height']!, _heightMeta));
    }
    if (data.containsKey('checksum_sha256')) {
      context.handle(
          _checksumSha256Meta,
          checksumSha256.isAcceptableOrUnknown(
              data['checksum_sha256']!, _checksumSha256Meta));
    } else if (isInserting) {
      context.missing(_checksumSha256Meta);
    }
    if (data.containsKey('upload_state')) {
      context.handle(
          _uploadStateMeta,
          uploadState.isAcceptableOrUnknown(
              data['upload_state']!, _uploadStateMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('is_primary')) {
      context.handle(_isPrimaryMeta,
          isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalMediaMetadataRecord map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMediaMetadataRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      itemId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}item_id']),
      localPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}local_path'])!,
      thumbnailPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}thumbnail_path']),
      remoteObjectKey: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}remote_object_key']),
      mimeType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mime_type'])!,
      byteSize: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}byte_size'])!,
      width: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}width']),
      height: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}height']),
      checksumSha256: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}checksum_sha256'])!,
      uploadState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upload_state'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      isPrimary: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_primary'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalMediaMetadataTable createAlias(String alias) {
    return $LocalMediaMetadataTable(attachedDatabase, alias);
  }
}

class LocalMediaMetadataRecord extends DataClass
    implements Insertable<LocalMediaMetadataRecord> {
  final String id;
  final String? itemId;
  final String localPath;
  final String? thumbnailPath;
  final String? remoteObjectKey;
  final String mimeType;
  final int byteSize;
  final int? width;
  final int? height;
  final String checksumSha256;
  final String uploadState;
  final int sortOrder;
  final bool isPrimary;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalMediaMetadataRecord(
      {required this.id,
      this.itemId,
      required this.localPath,
      this.thumbnailPath,
      this.remoteObjectKey,
      required this.mimeType,
      required this.byteSize,
      this.width,
      this.height,
      required this.checksumSha256,
      required this.uploadState,
      required this.sortOrder,
      required this.isPrimary,
      required this.version,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || itemId != null) {
      map['item_id'] = Variable<String>(itemId);
    }
    map['local_path'] = Variable<String>(localPath);
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    if (!nullToAbsent || remoteObjectKey != null) {
      map['remote_object_key'] = Variable<String>(remoteObjectKey);
    }
    map['mime_type'] = Variable<String>(mimeType);
    map['byte_size'] = Variable<int>(byteSize);
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    map['checksum_sha256'] = Variable<String>(checksumSha256);
    map['upload_state'] = Variable<String>(uploadState);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_primary'] = Variable<bool>(isPrimary);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalMediaMetadataCompanion toCompanion(bool nullToAbsent) {
    return LocalMediaMetadataCompanion(
      id: Value(id),
      itemId:
          itemId == null && nullToAbsent ? const Value.absent() : Value(itemId),
      localPath: Value(localPath),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      remoteObjectKey: remoteObjectKey == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteObjectKey),
      mimeType: Value(mimeType),
      byteSize: Value(byteSize),
      width:
          width == null && nullToAbsent ? const Value.absent() : Value(width),
      height:
          height == null && nullToAbsent ? const Value.absent() : Value(height),
      checksumSha256: Value(checksumSha256),
      uploadState: Value(uploadState),
      sortOrder: Value(sortOrder),
      isPrimary: Value(isPrimary),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalMediaMetadataRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMediaMetadataRecord(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String?>(json['itemId']),
      localPath: serializer.fromJson<String>(json['localPath']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      remoteObjectKey: serializer.fromJson<String?>(json['remoteObjectKey']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      byteSize: serializer.fromJson<int>(json['byteSize']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      checksumSha256: serializer.fromJson<String>(json['checksumSha256']),
      uploadState: serializer.fromJson<String>(json['uploadState']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String?>(itemId),
      'localPath': serializer.toJson<String>(localPath),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'remoteObjectKey': serializer.toJson<String?>(remoteObjectKey),
      'mimeType': serializer.toJson<String>(mimeType),
      'byteSize': serializer.toJson<int>(byteSize),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'checksumSha256': serializer.toJson<String>(checksumSha256),
      'uploadState': serializer.toJson<String>(uploadState),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalMediaMetadataRecord copyWith(
          {String? id,
          Value<String?> itemId = const Value.absent(),
          String? localPath,
          Value<String?> thumbnailPath = const Value.absent(),
          Value<String?> remoteObjectKey = const Value.absent(),
          String? mimeType,
          int? byteSize,
          Value<int?> width = const Value.absent(),
          Value<int?> height = const Value.absent(),
          String? checksumSha256,
          String? uploadState,
          int? sortOrder,
          bool? isPrimary,
          int? version,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalMediaMetadataRecord(
        id: id ?? this.id,
        itemId: itemId.present ? itemId.value : this.itemId,
        localPath: localPath ?? this.localPath,
        thumbnailPath:
            thumbnailPath.present ? thumbnailPath.value : this.thumbnailPath,
        remoteObjectKey: remoteObjectKey.present
            ? remoteObjectKey.value
            : this.remoteObjectKey,
        mimeType: mimeType ?? this.mimeType,
        byteSize: byteSize ?? this.byteSize,
        width: width.present ? width.value : this.width,
        height: height.present ? height.value : this.height,
        checksumSha256: checksumSha256 ?? this.checksumSha256,
        uploadState: uploadState ?? this.uploadState,
        sortOrder: sortOrder ?? this.sortOrder,
        isPrimary: isPrimary ?? this.isPrimary,
        version: version ?? this.version,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalMediaMetadataRecord copyWithCompanion(LocalMediaMetadataCompanion data) {
    return LocalMediaMetadataRecord(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      remoteObjectKey: data.remoteObjectKey.present
          ? data.remoteObjectKey.value
          : this.remoteObjectKey,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      byteSize: data.byteSize.present ? data.byteSize.value : this.byteSize,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      checksumSha256: data.checksumSha256.present
          ? data.checksumSha256.value
          : this.checksumSha256,
      uploadState:
          data.uploadState.present ? data.uploadState.value : this.uploadState,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMediaMetadataRecord(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('localPath: $localPath, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('remoteObjectKey: $remoteObjectKey, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteSize: $byteSize, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('checksumSha256: $checksumSha256, ')
          ..write('uploadState: $uploadState, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      itemId,
      localPath,
      thumbnailPath,
      remoteObjectKey,
      mimeType,
      byteSize,
      width,
      height,
      checksumSha256,
      uploadState,
      sortOrder,
      isPrimary,
      version,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMediaMetadataRecord &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.localPath == this.localPath &&
          other.thumbnailPath == this.thumbnailPath &&
          other.remoteObjectKey == this.remoteObjectKey &&
          other.mimeType == this.mimeType &&
          other.byteSize == this.byteSize &&
          other.width == this.width &&
          other.height == this.height &&
          other.checksumSha256 == this.checksumSha256 &&
          other.uploadState == this.uploadState &&
          other.sortOrder == this.sortOrder &&
          other.isPrimary == this.isPrimary &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalMediaMetadataCompanion
    extends UpdateCompanion<LocalMediaMetadataRecord> {
  final Value<String> id;
  final Value<String?> itemId;
  final Value<String> localPath;
  final Value<String?> thumbnailPath;
  final Value<String?> remoteObjectKey;
  final Value<String> mimeType;
  final Value<int> byteSize;
  final Value<int?> width;
  final Value<int?> height;
  final Value<String> checksumSha256;
  final Value<String> uploadState;
  final Value<int> sortOrder;
  final Value<bool> isPrimary;
  final Value<int> version;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalMediaMetadataCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.localPath = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.remoteObjectKey = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.checksumSha256 = const Value.absent(),
    this.uploadState = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMediaMetadataCompanion.insert({
    required String id,
    this.itemId = const Value.absent(),
    required String localPath,
    this.thumbnailPath = const Value.absent(),
    this.remoteObjectKey = const Value.absent(),
    required String mimeType,
    required int byteSize,
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    required String checksumSha256,
    this.uploadState = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        localPath = Value(localPath),
        mimeType = Value(mimeType),
        byteSize = Value(byteSize),
        checksumSha256 = Value(checksumSha256);
  static Insertable<LocalMediaMetadataRecord> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<String>? localPath,
    Expression<String>? thumbnailPath,
    Expression<String>? remoteObjectKey,
    Expression<String>? mimeType,
    Expression<int>? byteSize,
    Expression<int>? width,
    Expression<int>? height,
    Expression<String>? checksumSha256,
    Expression<String>? uploadState,
    Expression<int>? sortOrder,
    Expression<bool>? isPrimary,
    Expression<int>? version,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (localPath != null) 'local_path': localPath,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (remoteObjectKey != null) 'remote_object_key': remoteObjectKey,
      if (mimeType != null) 'mime_type': mimeType,
      if (byteSize != null) 'byte_size': byteSize,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (checksumSha256 != null) 'checksum_sha256': checksumSha256,
      if (uploadState != null) 'upload_state': uploadState,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMediaMetadataCompanion copyWith(
      {Value<String>? id,
      Value<String?>? itemId,
      Value<String>? localPath,
      Value<String?>? thumbnailPath,
      Value<String?>? remoteObjectKey,
      Value<String>? mimeType,
      Value<int>? byteSize,
      Value<int?>? width,
      Value<int?>? height,
      Value<String>? checksumSha256,
      Value<String>? uploadState,
      Value<int>? sortOrder,
      Value<bool>? isPrimary,
      Value<int>? version,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocalMediaMetadataCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      localPath: localPath ?? this.localPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      remoteObjectKey: remoteObjectKey ?? this.remoteObjectKey,
      mimeType: mimeType ?? this.mimeType,
      byteSize: byteSize ?? this.byteSize,
      width: width ?? this.width,
      height: height ?? this.height,
      checksumSha256: checksumSha256 ?? this.checksumSha256,
      uploadState: uploadState ?? this.uploadState,
      sortOrder: sortOrder ?? this.sortOrder,
      isPrimary: isPrimary ?? this.isPrimary,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (remoteObjectKey.present) {
      map['remote_object_key'] = Variable<String>(remoteObjectKey.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (byteSize.present) {
      map['byte_size'] = Variable<int>(byteSize.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (checksumSha256.present) {
      map['checksum_sha256'] = Variable<String>(checksumSha256.value);
    }
    if (uploadState.present) {
      map['upload_state'] = Variable<String>(uploadState.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMediaMetadataCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('localPath: $localPath, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('remoteObjectKey: $remoteObjectKey, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteSize: $byteSize, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('checksumSha256: $checksumSha256, ')
          ..write('uploadState: $uploadState, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutfitsTable extends Outfits
    with TableInfo<$OutfitsTable, OutfitRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _occasionMeta =
      const VerificationMeta('occasion');
  @override
  late final GeneratedColumn<String> occasion = GeneratedColumn<String>(
      'occasion', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _referenceMediaIdMeta =
      const VerificationMeta('referenceMediaId');
  @override
  late final GeneratedColumn<String> referenceMediaId = GeneratedColumn<String>(
      'reference_media_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isFavoriteMeta =
      const VerificationMeta('isFavorite');
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
      'is_favorite', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_favorite" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _wearCountMeta =
      const VerificationMeta('wearCount');
  @override
  late final GeneratedColumn<int> wearCount = GeneratedColumn<int>(
      'wear_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastWornAtMeta =
      const VerificationMeta('lastWornAt');
  @override
  late final GeneratedColumn<DateTime> lastWornAt = GeneratedColumn<DateTime>(
      'last_worn_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        notes,
        occasion,
        referenceMediaId,
        isFavorite,
        wearCount,
        lastWornAt,
        version,
        syncState,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfits';
  @override
  VerificationContext validateIntegrity(Insertable<OutfitRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('occasion')) {
      context.handle(_occasionMeta,
          occasion.isAcceptableOrUnknown(data['occasion']!, _occasionMeta));
    }
    if (data.containsKey('reference_media_id')) {
      context.handle(
          _referenceMediaIdMeta,
          referenceMediaId.isAcceptableOrUnknown(
              data['reference_media_id']!, _referenceMediaIdMeta));
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
          _isFavoriteMeta,
          isFavorite.isAcceptableOrUnknown(
              data['is_favorite']!, _isFavoriteMeta));
    }
    if (data.containsKey('wear_count')) {
      context.handle(_wearCountMeta,
          wearCount.isAcceptableOrUnknown(data['wear_count']!, _wearCountMeta));
    }
    if (data.containsKey('last_worn_at')) {
      context.handle(
          _lastWornAtMeta,
          lastWornAt.isAcceptableOrUnknown(
              data['last_worn_at']!, _lastWornAtMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutfitRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutfitRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      occasion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}occasion']),
      referenceMediaId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}reference_media_id']),
      isFavorite: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_favorite'])!,
      wearCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}wear_count'])!,
      lastWornAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_worn_at']),
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $OutfitsTable createAlias(String alias) {
    return $OutfitsTable(attachedDatabase, alias);
  }
}

class OutfitRecord extends DataClass implements Insertable<OutfitRecord> {
  final String id;
  final String name;
  final String? notes;
  final String? occasion;
  final String? referenceMediaId;
  final bool isFavorite;
  final int wearCount;
  final DateTime? lastWornAt;
  final int version;
  final String syncState;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const OutfitRecord(
      {required this.id,
      required this.name,
      this.notes,
      this.occasion,
      this.referenceMediaId,
      required this.isFavorite,
      required this.wearCount,
      this.lastWornAt,
      required this.version,
      required this.syncState,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || occasion != null) {
      map['occasion'] = Variable<String>(occasion);
    }
    if (!nullToAbsent || referenceMediaId != null) {
      map['reference_media_id'] = Variable<String>(referenceMediaId);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['wear_count'] = Variable<int>(wearCount);
    if (!nullToAbsent || lastWornAt != null) {
      map['last_worn_at'] = Variable<DateTime>(lastWornAt);
    }
    map['version'] = Variable<int>(version);
    map['sync_state'] = Variable<String>(syncState);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  OutfitsCompanion toCompanion(bool nullToAbsent) {
    return OutfitsCompanion(
      id: Value(id),
      name: Value(name),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      occasion: occasion == null && nullToAbsent
          ? const Value.absent()
          : Value(occasion),
      referenceMediaId: referenceMediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceMediaId),
      isFavorite: Value(isFavorite),
      wearCount: Value(wearCount),
      lastWornAt: lastWornAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastWornAt),
      version: Value(version),
      syncState: Value(syncState),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory OutfitRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutfitRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      notes: serializer.fromJson<String?>(json['notes']),
      occasion: serializer.fromJson<String?>(json['occasion']),
      referenceMediaId: serializer.fromJson<String?>(json['referenceMediaId']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      wearCount: serializer.fromJson<int>(json['wearCount']),
      lastWornAt: serializer.fromJson<DateTime?>(json['lastWornAt']),
      version: serializer.fromJson<int>(json['version']),
      syncState: serializer.fromJson<String>(json['syncState']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'notes': serializer.toJson<String?>(notes),
      'occasion': serializer.toJson<String?>(occasion),
      'referenceMediaId': serializer.toJson<String?>(referenceMediaId),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'wearCount': serializer.toJson<int>(wearCount),
      'lastWornAt': serializer.toJson<DateTime?>(lastWornAt),
      'version': serializer.toJson<int>(version),
      'syncState': serializer.toJson<String>(syncState),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  OutfitRecord copyWith(
          {String? id,
          String? name,
          Value<String?> notes = const Value.absent(),
          Value<String?> occasion = const Value.absent(),
          Value<String?> referenceMediaId = const Value.absent(),
          bool? isFavorite,
          int? wearCount,
          Value<DateTime?> lastWornAt = const Value.absent(),
          int? version,
          String? syncState,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      OutfitRecord(
        id: id ?? this.id,
        name: name ?? this.name,
        notes: notes.present ? notes.value : this.notes,
        occasion: occasion.present ? occasion.value : this.occasion,
        referenceMediaId: referenceMediaId.present
            ? referenceMediaId.value
            : this.referenceMediaId,
        isFavorite: isFavorite ?? this.isFavorite,
        wearCount: wearCount ?? this.wearCount,
        lastWornAt: lastWornAt.present ? lastWornAt.value : this.lastWornAt,
        version: version ?? this.version,
        syncState: syncState ?? this.syncState,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  OutfitRecord copyWithCompanion(OutfitsCompanion data) {
    return OutfitRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      notes: data.notes.present ? data.notes.value : this.notes,
      occasion: data.occasion.present ? data.occasion.value : this.occasion,
      referenceMediaId: data.referenceMediaId.present
          ? data.referenceMediaId.value
          : this.referenceMediaId,
      isFavorite:
          data.isFavorite.present ? data.isFavorite.value : this.isFavorite,
      wearCount: data.wearCount.present ? data.wearCount.value : this.wearCount,
      lastWornAt:
          data.lastWornAt.present ? data.lastWornAt.value : this.lastWornAt,
      version: data.version.present ? data.version.value : this.version,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutfitRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('occasion: $occasion, ')
          ..write('referenceMediaId: $referenceMediaId, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('wearCount: $wearCount, ')
          ..write('lastWornAt: $lastWornAt, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      notes,
      occasion,
      referenceMediaId,
      isFavorite,
      wearCount,
      lastWornAt,
      version,
      syncState,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutfitRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.notes == this.notes &&
          other.occasion == this.occasion &&
          other.referenceMediaId == this.referenceMediaId &&
          other.isFavorite == this.isFavorite &&
          other.wearCount == this.wearCount &&
          other.lastWornAt == this.lastWornAt &&
          other.version == this.version &&
          other.syncState == this.syncState &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class OutfitsCompanion extends UpdateCompanion<OutfitRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> notes;
  final Value<String?> occasion;
  final Value<String?> referenceMediaId;
  final Value<bool> isFavorite;
  final Value<int> wearCount;
  final Value<DateTime?> lastWornAt;
  final Value<int> version;
  final Value<String> syncState;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const OutfitsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.notes = const Value.absent(),
    this.occasion = const Value.absent(),
    this.referenceMediaId = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.wearCount = const Value.absent(),
    this.lastWornAt = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitsCompanion.insert({
    required String id,
    required String name,
    this.notes = const Value.absent(),
    this.occasion = const Value.absent(),
    this.referenceMediaId = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.wearCount = const Value.absent(),
    this.lastWornAt = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name);
  static Insertable<OutfitRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? notes,
    Expression<String>? occasion,
    Expression<String>? referenceMediaId,
    Expression<bool>? isFavorite,
    Expression<int>? wearCount,
    Expression<DateTime>? lastWornAt,
    Expression<int>? version,
    Expression<String>? syncState,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (notes != null) 'notes': notes,
      if (occasion != null) 'occasion': occasion,
      if (referenceMediaId != null) 'reference_media_id': referenceMediaId,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (wearCount != null) 'wear_count': wearCount,
      if (lastWornAt != null) 'last_worn_at': lastWornAt,
      if (version != null) 'version': version,
      if (syncState != null) 'sync_state': syncState,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? notes,
      Value<String?>? occasion,
      Value<String?>? referenceMediaId,
      Value<bool>? isFavorite,
      Value<int>? wearCount,
      Value<DateTime?>? lastWornAt,
      Value<int>? version,
      Value<String>? syncState,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return OutfitsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      occasion: occasion ?? this.occasion,
      referenceMediaId: referenceMediaId ?? this.referenceMediaId,
      isFavorite: isFavorite ?? this.isFavorite,
      wearCount: wearCount ?? this.wearCount,
      lastWornAt: lastWornAt ?? this.lastWornAt,
      version: version ?? this.version,
      syncState: syncState ?? this.syncState,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (occasion.present) {
      map['occasion'] = Variable<String>(occasion.value);
    }
    if (referenceMediaId.present) {
      map['reference_media_id'] = Variable<String>(referenceMediaId.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (wearCount.present) {
      map['wear_count'] = Variable<int>(wearCount.value);
    }
    if (lastWornAt.present) {
      map['last_worn_at'] = Variable<DateTime>(lastWornAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('occasion: $occasion, ')
          ..write('referenceMediaId: $referenceMediaId, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('wearCount: $wearCount, ')
          ..write('lastWornAt: $lastWornAt, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutfitItemsTable extends OutfitItems
    with TableInfo<$OutfitItemsTable, OutfitItemRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _outfitIdMeta =
      const VerificationMeta('outfitId');
  @override
  late final GeneratedColumn<String> outfitId = GeneratedColumn<String>(
      'outfit_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _clothingItemIdMeta =
      const VerificationMeta('clothingItemId');
  @override
  late final GeneratedColumn<String> clothingItemId = GeneratedColumn<String>(
      'clothing_item_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, outfitId, clothingItemId, sortOrder, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfit_items';
  @override
  VerificationContext validateIntegrity(Insertable<OutfitItemRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('outfit_id')) {
      context.handle(_outfitIdMeta,
          outfitId.isAcceptableOrUnknown(data['outfit_id']!, _outfitIdMeta));
    } else if (isInserting) {
      context.missing(_outfitIdMeta);
    }
    if (data.containsKey('clothing_item_id')) {
      context.handle(
          _clothingItemIdMeta,
          clothingItemId.isAcceptableOrUnknown(
              data['clothing_item_id']!, _clothingItemIdMeta));
    } else if (isInserting) {
      context.missing(_clothingItemIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutfitItemRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutfitItemRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      outfitId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}outfit_id'])!,
      clothingItemId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}clothing_item_id'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $OutfitItemsTable createAlias(String alias) {
    return $OutfitItemsTable(attachedDatabase, alias);
  }
}

class OutfitItemRecord extends DataClass
    implements Insertable<OutfitItemRecord> {
  final String id;
  final String outfitId;
  final String clothingItemId;
  final int sortOrder;
  final DateTime createdAt;
  const OutfitItemRecord(
      {required this.id,
      required this.outfitId,
      required this.clothingItemId,
      required this.sortOrder,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['outfit_id'] = Variable<String>(outfitId);
    map['clothing_item_id'] = Variable<String>(clothingItemId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutfitItemsCompanion toCompanion(bool nullToAbsent) {
    return OutfitItemsCompanion(
      id: Value(id),
      outfitId: Value(outfitId),
      clothingItemId: Value(clothingItemId),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory OutfitItemRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutfitItemRecord(
      id: serializer.fromJson<String>(json['id']),
      outfitId: serializer.fromJson<String>(json['outfitId']),
      clothingItemId: serializer.fromJson<String>(json['clothingItemId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'outfitId': serializer.toJson<String>(outfitId),
      'clothingItemId': serializer.toJson<String>(clothingItemId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutfitItemRecord copyWith(
          {String? id,
          String? outfitId,
          String? clothingItemId,
          int? sortOrder,
          DateTime? createdAt}) =>
      OutfitItemRecord(
        id: id ?? this.id,
        outfitId: outfitId ?? this.outfitId,
        clothingItemId: clothingItemId ?? this.clothingItemId,
        sortOrder: sortOrder ?? this.sortOrder,
        createdAt: createdAt ?? this.createdAt,
      );
  OutfitItemRecord copyWithCompanion(OutfitItemsCompanion data) {
    return OutfitItemRecord(
      id: data.id.present ? data.id.value : this.id,
      outfitId: data.outfitId.present ? data.outfitId.value : this.outfitId,
      clothingItemId: data.clothingItemId.present
          ? data.clothingItemId.value
          : this.clothingItemId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutfitItemRecord(')
          ..write('id: $id, ')
          ..write('outfitId: $outfitId, ')
          ..write('clothingItemId: $clothingItemId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, outfitId, clothingItemId, sortOrder, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutfitItemRecord &&
          other.id == this.id &&
          other.outfitId == this.outfitId &&
          other.clothingItemId == this.clothingItemId &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class OutfitItemsCompanion extends UpdateCompanion<OutfitItemRecord> {
  final Value<String> id;
  final Value<String> outfitId;
  final Value<String> clothingItemId;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const OutfitItemsCompanion({
    this.id = const Value.absent(),
    this.outfitId = const Value.absent(),
    this.clothingItemId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitItemsCompanion.insert({
    required String id,
    required String outfitId,
    required String clothingItemId,
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        outfitId = Value(outfitId),
        clothingItemId = Value(clothingItemId);
  static Insertable<OutfitItemRecord> custom({
    Expression<String>? id,
    Expression<String>? outfitId,
    Expression<String>? clothingItemId,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (outfitId != null) 'outfit_id': outfitId,
      if (clothingItemId != null) 'clothing_item_id': clothingItemId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? outfitId,
      Value<String>? clothingItemId,
      Value<int>? sortOrder,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return OutfitItemsCompanion(
      id: id ?? this.id,
      outfitId: outfitId ?? this.outfitId,
      clothingItemId: clothingItemId ?? this.clothingItemId,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (outfitId.present) {
      map['outfit_id'] = Variable<String>(outfitId.value);
    }
    if (clothingItemId.present) {
      map['clothing_item_id'] = Variable<String>(clothingItemId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitItemsCompanion(')
          ..write('id: $id, ')
          ..write('outfitId: $outfitId, ')
          ..write('clothingItemId: $clothingItemId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutfitLogsTable extends OutfitLogs
    with TableInfo<$OutfitLogsTable, OutfitLogRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _outfitIdMeta =
      const VerificationMeta('outfitId');
  @override
  late final GeneratedColumn<String> outfitId = GeneratedColumn<String>(
      'outfit_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _wornDateMeta =
      const VerificationMeta('wornDate');
  @override
  late final GeneratedColumn<String> wornDate = GeneratedColumn<String>(
      'worn_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _weatherSummaryMeta =
      const VerificationMeta('weatherSummary');
  @override
  late final GeneratedColumn<String> weatherSummary = GeneratedColumn<String>(
      'weather_summary', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, outfitId, wornDate, notes, weatherSummary, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfit_logs';
  @override
  VerificationContext validateIntegrity(Insertable<OutfitLogRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('outfit_id')) {
      context.handle(_outfitIdMeta,
          outfitId.isAcceptableOrUnknown(data['outfit_id']!, _outfitIdMeta));
    } else if (isInserting) {
      context.missing(_outfitIdMeta);
    }
    if (data.containsKey('worn_date')) {
      context.handle(_wornDateMeta,
          wornDate.isAcceptableOrUnknown(data['worn_date']!, _wornDateMeta));
    } else if (isInserting) {
      context.missing(_wornDateMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('weather_summary')) {
      context.handle(
          _weatherSummaryMeta,
          weatherSummary.isAcceptableOrUnknown(
              data['weather_summary']!, _weatherSummaryMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutfitLogRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutfitLogRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      outfitId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}outfit_id'])!,
      wornDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}worn_date'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      weatherSummary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}weather_summary']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $OutfitLogsTable createAlias(String alias) {
    return $OutfitLogsTable(attachedDatabase, alias);
  }
}

class OutfitLogRecord extends DataClass implements Insertable<OutfitLogRecord> {
  final String id;
  final String outfitId;
  final String wornDate;
  final String? notes;
  final String? weatherSummary;
  final DateTime createdAt;
  const OutfitLogRecord(
      {required this.id,
      required this.outfitId,
      required this.wornDate,
      this.notes,
      this.weatherSummary,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['outfit_id'] = Variable<String>(outfitId);
    map['worn_date'] = Variable<String>(wornDate);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || weatherSummary != null) {
      map['weather_summary'] = Variable<String>(weatherSummary);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutfitLogsCompanion toCompanion(bool nullToAbsent) {
    return OutfitLogsCompanion(
      id: Value(id),
      outfitId: Value(outfitId),
      wornDate: Value(wornDate),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      weatherSummary: weatherSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(weatherSummary),
      createdAt: Value(createdAt),
    );
  }

  factory OutfitLogRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutfitLogRecord(
      id: serializer.fromJson<String>(json['id']),
      outfitId: serializer.fromJson<String>(json['outfitId']),
      wornDate: serializer.fromJson<String>(json['wornDate']),
      notes: serializer.fromJson<String?>(json['notes']),
      weatherSummary: serializer.fromJson<String?>(json['weatherSummary']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'outfitId': serializer.toJson<String>(outfitId),
      'wornDate': serializer.toJson<String>(wornDate),
      'notes': serializer.toJson<String?>(notes),
      'weatherSummary': serializer.toJson<String?>(weatherSummary),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutfitLogRecord copyWith(
          {String? id,
          String? outfitId,
          String? wornDate,
          Value<String?> notes = const Value.absent(),
          Value<String?> weatherSummary = const Value.absent(),
          DateTime? createdAt}) =>
      OutfitLogRecord(
        id: id ?? this.id,
        outfitId: outfitId ?? this.outfitId,
        wornDate: wornDate ?? this.wornDate,
        notes: notes.present ? notes.value : this.notes,
        weatherSummary:
            weatherSummary.present ? weatherSummary.value : this.weatherSummary,
        createdAt: createdAt ?? this.createdAt,
      );
  OutfitLogRecord copyWithCompanion(OutfitLogsCompanion data) {
    return OutfitLogRecord(
      id: data.id.present ? data.id.value : this.id,
      outfitId: data.outfitId.present ? data.outfitId.value : this.outfitId,
      wornDate: data.wornDate.present ? data.wornDate.value : this.wornDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      weatherSummary: data.weatherSummary.present
          ? data.weatherSummary.value
          : this.weatherSummary,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutfitLogRecord(')
          ..write('id: $id, ')
          ..write('outfitId: $outfitId, ')
          ..write('wornDate: $wornDate, ')
          ..write('notes: $notes, ')
          ..write('weatherSummary: $weatherSummary, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, outfitId, wornDate, notes, weatherSummary, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutfitLogRecord &&
          other.id == this.id &&
          other.outfitId == this.outfitId &&
          other.wornDate == this.wornDate &&
          other.notes == this.notes &&
          other.weatherSummary == this.weatherSummary &&
          other.createdAt == this.createdAt);
}

class OutfitLogsCompanion extends UpdateCompanion<OutfitLogRecord> {
  final Value<String> id;
  final Value<String> outfitId;
  final Value<String> wornDate;
  final Value<String?> notes;
  final Value<String?> weatherSummary;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const OutfitLogsCompanion({
    this.id = const Value.absent(),
    this.outfitId = const Value.absent(),
    this.wornDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.weatherSummary = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitLogsCompanion.insert({
    required String id,
    required String outfitId,
    required String wornDate,
    this.notes = const Value.absent(),
    this.weatherSummary = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        outfitId = Value(outfitId),
        wornDate = Value(wornDate);
  static Insertable<OutfitLogRecord> custom({
    Expression<String>? id,
    Expression<String>? outfitId,
    Expression<String>? wornDate,
    Expression<String>? notes,
    Expression<String>? weatherSummary,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (outfitId != null) 'outfit_id': outfitId,
      if (wornDate != null) 'worn_date': wornDate,
      if (notes != null) 'notes': notes,
      if (weatherSummary != null) 'weather_summary': weatherSummary,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? outfitId,
      Value<String>? wornDate,
      Value<String?>? notes,
      Value<String?>? weatherSummary,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return OutfitLogsCompanion(
      id: id ?? this.id,
      outfitId: outfitId ?? this.outfitId,
      wornDate: wornDate ?? this.wornDate,
      notes: notes ?? this.notes,
      weatherSummary: weatherSummary ?? this.weatherSummary,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (outfitId.present) {
      map['outfit_id'] = Variable<String>(outfitId.value);
    }
    if (wornDate.present) {
      map['worn_date'] = Variable<String>(wornDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (weatherSummary.present) {
      map['weather_summary'] = Variable<String>(weatherSummary.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitLogsCompanion(')
          ..write('id: $id, ')
          ..write('outfitId: $outfitId, ')
          ..write('wornDate: $wornDate, ')
          ..write('notes: $notes, ')
          ..write('weatherSummary: $weatherSummary, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiChatMessagesTable extends AiChatMessages
    with TableInfo<$AiChatMessagesTable, AiChatMessageRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiChatMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sessionIdMeta =
      const VerificationMeta('sessionId');
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
      'session_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('default'));
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _recommendedItemIdsJsonMeta =
      const VerificationMeta('recommendedItemIdsJson');
  @override
  late final GeneratedColumn<String> recommendedItemIdsJson =
      GeneratedColumn<String>('recommended_item_ids_json', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('[]'));
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('fallback'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, sessionId, role, content, recommendedItemIdsJson, source, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_chat_messages';
  @override
  VerificationContext validateIntegrity(
      Insertable<AiChatMessageRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(_sessionIdMeta,
          sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta));
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('recommended_item_ids_json')) {
      context.handle(
          _recommendedItemIdsJsonMeta,
          recommendedItemIdsJson.isAcceptableOrUnknown(
              data['recommended_item_ids_json']!, _recommendedItemIdsJsonMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiChatMessageRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiChatMessageRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      sessionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}session_id'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      recommendedItemIdsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}recommended_item_ids_json'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $AiChatMessagesTable createAlias(String alias) {
    return $AiChatMessagesTable(attachedDatabase, alias);
  }
}

class AiChatMessageRecord extends DataClass
    implements Insertable<AiChatMessageRecord> {
  final String id;
  final String sessionId;
  final String role;
  final String content;
  final String recommendedItemIdsJson;
  final String source;
  final DateTime createdAt;
  const AiChatMessageRecord(
      {required this.id,
      required this.sessionId,
      required this.role,
      required this.content,
      required this.recommendedItemIdsJson,
      required this.source,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    map['recommended_item_ids_json'] = Variable<String>(recommendedItemIdsJson);
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AiChatMessagesCompanion toCompanion(bool nullToAbsent) {
    return AiChatMessagesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      role: Value(role),
      content: Value(content),
      recommendedItemIdsJson: Value(recommendedItemIdsJson),
      source: Value(source),
      createdAt: Value(createdAt),
    );
  }

  factory AiChatMessageRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiChatMessageRecord(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      recommendedItemIdsJson:
          serializer.fromJson<String>(json['recommendedItemIdsJson']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'recommendedItemIdsJson':
          serializer.toJson<String>(recommendedItemIdsJson),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AiChatMessageRecord copyWith(
          {String? id,
          String? sessionId,
          String? role,
          String? content,
          String? recommendedItemIdsJson,
          String? source,
          DateTime? createdAt}) =>
      AiChatMessageRecord(
        id: id ?? this.id,
        sessionId: sessionId ?? this.sessionId,
        role: role ?? this.role,
        content: content ?? this.content,
        recommendedItemIdsJson:
            recommendedItemIdsJson ?? this.recommendedItemIdsJson,
        source: source ?? this.source,
        createdAt: createdAt ?? this.createdAt,
      );
  AiChatMessageRecord copyWithCompanion(AiChatMessagesCompanion data) {
    return AiChatMessageRecord(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      recommendedItemIdsJson: data.recommendedItemIdsJson.present
          ? data.recommendedItemIdsJson.value
          : this.recommendedItemIdsJson,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiChatMessageRecord(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('recommendedItemIdsJson: $recommendedItemIdsJson, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, sessionId, role, content, recommendedItemIdsJson, source, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiChatMessageRecord &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.role == this.role &&
          other.content == this.content &&
          other.recommendedItemIdsJson == this.recommendedItemIdsJson &&
          other.source == this.source &&
          other.createdAt == this.createdAt);
}

class AiChatMessagesCompanion extends UpdateCompanion<AiChatMessageRecord> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> role;
  final Value<String> content;
  final Value<String> recommendedItemIdsJson;
  final Value<String> source;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AiChatMessagesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.recommendedItemIdsJson = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiChatMessagesCompanion.insert({
    required String id,
    this.sessionId = const Value.absent(),
    required String role,
    required String content,
    this.recommendedItemIdsJson = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        role = Value(role),
        content = Value(content);
  static Insertable<AiChatMessageRecord> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<String>? recommendedItemIdsJson,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (recommendedItemIdsJson != null)
        'recommended_item_ids_json': recommendedItemIdsJson,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiChatMessagesCompanion copyWith(
      {Value<String>? id,
      Value<String>? sessionId,
      Value<String>? role,
      Value<String>? content,
      Value<String>? recommendedItemIdsJson,
      Value<String>? source,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return AiChatMessagesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      role: role ?? this.role,
      content: content ?? this.content,
      recommendedItemIdsJson:
          recommendedItemIdsJson ?? this.recommendedItemIdsJson,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (recommendedItemIdsJson.present) {
      map['recommended_item_ids_json'] =
          Variable<String>(recommendedItemIdsJson.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiChatMessagesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('recommendedItemIdsJson: $recommendedItemIdsJson, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AvatarProfilesTable extends AvatarProfiles
    with TableInfo<$AvatarProfilesTable, AvatarProfileRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AvatarProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
      'mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('preset'));
  static const VerificationMeta _presetIdMeta =
      const VerificationMeta('presetId');
  @override
  late final GeneratedColumn<String> presetId = GeneratedColumn<String>(
      'preset_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('minimal_neutral_01'));
  static const VerificationMeta _modelAssetPathMeta =
      const VerificationMeta('modelAssetPath');
  @override
  late final GeneratedColumn<String> modelAssetPath = GeneratedColumn<String>(
      'model_asset_path', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('assets/models/avatar_minimal_v1.glb'));
  static const VerificationMeta _skinToneHexMeta =
      const VerificationMeta('skinToneHex');
  @override
  late final GeneratedColumn<String> skinToneHex = GeneratedColumn<String>(
      'skin_tone_hex', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('#D8B49A'));
  static const VerificationMeta _hairStyleMeta =
      const VerificationMeta('hairStyle');
  @override
  late final GeneratedColumn<String> hairStyle = GeneratedColumn<String>(
      'hair_style', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('short_clean'));
  static const VerificationMeta _hairColorHexMeta =
      const VerificationMeta('hairColorHex');
  @override
  late final GeneratedColumn<String> hairColorHex = GeneratedColumn<String>(
      'hair_color_hex', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('#1E1D1B'));
  static const VerificationMeta _heightCmMeta =
      const VerificationMeta('heightCm');
  @override
  late final GeneratedColumn<int> heightCm = GeneratedColumn<int>(
      'height_cm', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(170));
  static const VerificationMeta _weightKgMeta =
      const VerificationMeta('weightKg');
  @override
  late final GeneratedColumn<int> weightKg = GeneratedColumn<int>(
      'weight_kg', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(65));
  static const VerificationMeta _photoMediaIdMeta =
      const VerificationMeta('photoMediaId');
  @override
  late final GeneratedColumn<String> photoMediaId = GeneratedColumn<String>(
      'photo_media_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _photoConsentGrantedMeta =
      const VerificationMeta('photoConsentGranted');
  @override
  late final GeneratedColumn<bool> photoConsentGranted = GeneratedColumn<bool>(
      'photo_consent_granted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("photo_consent_granted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _photoConsentAtMeta =
      const VerificationMeta('photoConsentAt');
  @override
  late final GeneratedColumn<DateTime> photoConsentAt =
      GeneratedColumn<DateTime>('photo_consent_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _retentionDaysMeta =
      const VerificationMeta('retentionDays');
  @override
  late final GeneratedColumn<int> retentionDays = GeneratedColumn<int>(
      'retention_days', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(30));
  static const VerificationMeta _animationEnabledMeta =
      const VerificationMeta('animationEnabled');
  @override
  late final GeneratedColumn<bool> animationEnabled = GeneratedColumn<bool>(
      'animation_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("animation_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        mode,
        presetId,
        modelAssetPath,
        skinToneHex,
        hairStyle,
        hairColorHex,
        heightCm,
        weightKg,
        photoMediaId,
        photoConsentGranted,
        photoConsentAt,
        retentionDays,
        animationEnabled,
        version,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'avatar_profiles';
  @override
  VerificationContext validateIntegrity(
      Insertable<AvatarProfileRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
          _modeMeta, mode.isAcceptableOrUnknown(data['mode']!, _modeMeta));
    }
    if (data.containsKey('preset_id')) {
      context.handle(_presetIdMeta,
          presetId.isAcceptableOrUnknown(data['preset_id']!, _presetIdMeta));
    }
    if (data.containsKey('model_asset_path')) {
      context.handle(
          _modelAssetPathMeta,
          modelAssetPath.isAcceptableOrUnknown(
              data['model_asset_path']!, _modelAssetPathMeta));
    }
    if (data.containsKey('skin_tone_hex')) {
      context.handle(
          _skinToneHexMeta,
          skinToneHex.isAcceptableOrUnknown(
              data['skin_tone_hex']!, _skinToneHexMeta));
    }
    if (data.containsKey('hair_style')) {
      context.handle(_hairStyleMeta,
          hairStyle.isAcceptableOrUnknown(data['hair_style']!, _hairStyleMeta));
    }
    if (data.containsKey('hair_color_hex')) {
      context.handle(
          _hairColorHexMeta,
          hairColorHex.isAcceptableOrUnknown(
              data['hair_color_hex']!, _hairColorHexMeta));
    }
    if (data.containsKey('height_cm')) {
      context.handle(_heightCmMeta,
          heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta));
    }
    if (data.containsKey('weight_kg')) {
      context.handle(_weightKgMeta,
          weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta));
    }
    if (data.containsKey('photo_media_id')) {
      context.handle(
          _photoMediaIdMeta,
          photoMediaId.isAcceptableOrUnknown(
              data['photo_media_id']!, _photoMediaIdMeta));
    }
    if (data.containsKey('photo_consent_granted')) {
      context.handle(
          _photoConsentGrantedMeta,
          photoConsentGranted.isAcceptableOrUnknown(
              data['photo_consent_granted']!, _photoConsentGrantedMeta));
    }
    if (data.containsKey('photo_consent_at')) {
      context.handle(
          _photoConsentAtMeta,
          photoConsentAt.isAcceptableOrUnknown(
              data['photo_consent_at']!, _photoConsentAtMeta));
    }
    if (data.containsKey('retention_days')) {
      context.handle(
          _retentionDaysMeta,
          retentionDays.isAcceptableOrUnknown(
              data['retention_days']!, _retentionDaysMeta));
    }
    if (data.containsKey('animation_enabled')) {
      context.handle(
          _animationEnabledMeta,
          animationEnabled.isAcceptableOrUnknown(
              data['animation_enabled']!, _animationEnabledMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AvatarProfileRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AvatarProfileRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      mode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mode'])!,
      presetId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}preset_id'])!,
      modelAssetPath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}model_asset_path'])!,
      skinToneHex: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}skin_tone_hex'])!,
      hairStyle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hair_style'])!,
      hairColorHex: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hair_color_hex'])!,
      heightCm: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}height_cm'])!,
      weightKg: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}weight_kg'])!,
      photoMediaId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}photo_media_id']),
      photoConsentGranted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}photo_consent_granted'])!,
      photoConsentAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}photo_consent_at']),
      retentionDays: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retention_days'])!,
      animationEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}animation_enabled'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $AvatarProfilesTable createAlias(String alias) {
    return $AvatarProfilesTable(attachedDatabase, alias);
  }
}

class AvatarProfileRecord extends DataClass
    implements Insertable<AvatarProfileRecord> {
  final String id;
  final String mode;
  final String presetId;
  final String modelAssetPath;
  final String skinToneHex;
  final String hairStyle;
  final String hairColorHex;
  final int heightCm;
  final int weightKg;
  final String? photoMediaId;
  final bool photoConsentGranted;
  final DateTime? photoConsentAt;
  final int retentionDays;
  final bool animationEnabled;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const AvatarProfileRecord(
      {required this.id,
      required this.mode,
      required this.presetId,
      required this.modelAssetPath,
      required this.skinToneHex,
      required this.hairStyle,
      required this.hairColorHex,
      required this.heightCm,
      required this.weightKg,
      this.photoMediaId,
      required this.photoConsentGranted,
      this.photoConsentAt,
      required this.retentionDays,
      required this.animationEnabled,
      required this.version,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['mode'] = Variable<String>(mode);
    map['preset_id'] = Variable<String>(presetId);
    map['model_asset_path'] = Variable<String>(modelAssetPath);
    map['skin_tone_hex'] = Variable<String>(skinToneHex);
    map['hair_style'] = Variable<String>(hairStyle);
    map['hair_color_hex'] = Variable<String>(hairColorHex);
    map['height_cm'] = Variable<int>(heightCm);
    map['weight_kg'] = Variable<int>(weightKg);
    if (!nullToAbsent || photoMediaId != null) {
      map['photo_media_id'] = Variable<String>(photoMediaId);
    }
    map['photo_consent_granted'] = Variable<bool>(photoConsentGranted);
    if (!nullToAbsent || photoConsentAt != null) {
      map['photo_consent_at'] = Variable<DateTime>(photoConsentAt);
    }
    map['retention_days'] = Variable<int>(retentionDays);
    map['animation_enabled'] = Variable<bool>(animationEnabled);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  AvatarProfilesCompanion toCompanion(bool nullToAbsent) {
    return AvatarProfilesCompanion(
      id: Value(id),
      mode: Value(mode),
      presetId: Value(presetId),
      modelAssetPath: Value(modelAssetPath),
      skinToneHex: Value(skinToneHex),
      hairStyle: Value(hairStyle),
      hairColorHex: Value(hairColorHex),
      heightCm: Value(heightCm),
      weightKg: Value(weightKg),
      photoMediaId: photoMediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoMediaId),
      photoConsentGranted: Value(photoConsentGranted),
      photoConsentAt: photoConsentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(photoConsentAt),
      retentionDays: Value(retentionDays),
      animationEnabled: Value(animationEnabled),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory AvatarProfileRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AvatarProfileRecord(
      id: serializer.fromJson<String>(json['id']),
      mode: serializer.fromJson<String>(json['mode']),
      presetId: serializer.fromJson<String>(json['presetId']),
      modelAssetPath: serializer.fromJson<String>(json['modelAssetPath']),
      skinToneHex: serializer.fromJson<String>(json['skinToneHex']),
      hairStyle: serializer.fromJson<String>(json['hairStyle']),
      hairColorHex: serializer.fromJson<String>(json['hairColorHex']),
      heightCm: serializer.fromJson<int>(json['heightCm']),
      weightKg: serializer.fromJson<int>(json['weightKg']),
      photoMediaId: serializer.fromJson<String?>(json['photoMediaId']),
      photoConsentGranted:
          serializer.fromJson<bool>(json['photoConsentGranted']),
      photoConsentAt: serializer.fromJson<DateTime?>(json['photoConsentAt']),
      retentionDays: serializer.fromJson<int>(json['retentionDays']),
      animationEnabled: serializer.fromJson<bool>(json['animationEnabled']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mode': serializer.toJson<String>(mode),
      'presetId': serializer.toJson<String>(presetId),
      'modelAssetPath': serializer.toJson<String>(modelAssetPath),
      'skinToneHex': serializer.toJson<String>(skinToneHex),
      'hairStyle': serializer.toJson<String>(hairStyle),
      'hairColorHex': serializer.toJson<String>(hairColorHex),
      'heightCm': serializer.toJson<int>(heightCm),
      'weightKg': serializer.toJson<int>(weightKg),
      'photoMediaId': serializer.toJson<String?>(photoMediaId),
      'photoConsentGranted': serializer.toJson<bool>(photoConsentGranted),
      'photoConsentAt': serializer.toJson<DateTime?>(photoConsentAt),
      'retentionDays': serializer.toJson<int>(retentionDays),
      'animationEnabled': serializer.toJson<bool>(animationEnabled),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  AvatarProfileRecord copyWith(
          {String? id,
          String? mode,
          String? presetId,
          String? modelAssetPath,
          String? skinToneHex,
          String? hairStyle,
          String? hairColorHex,
          int? heightCm,
          int? weightKg,
          Value<String?> photoMediaId = const Value.absent(),
          bool? photoConsentGranted,
          Value<DateTime?> photoConsentAt = const Value.absent(),
          int? retentionDays,
          bool? animationEnabled,
          int? version,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      AvatarProfileRecord(
        id: id ?? this.id,
        mode: mode ?? this.mode,
        presetId: presetId ?? this.presetId,
        modelAssetPath: modelAssetPath ?? this.modelAssetPath,
        skinToneHex: skinToneHex ?? this.skinToneHex,
        hairStyle: hairStyle ?? this.hairStyle,
        hairColorHex: hairColorHex ?? this.hairColorHex,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
        photoMediaId:
            photoMediaId.present ? photoMediaId.value : this.photoMediaId,
        photoConsentGranted: photoConsentGranted ?? this.photoConsentGranted,
        photoConsentAt:
            photoConsentAt.present ? photoConsentAt.value : this.photoConsentAt,
        retentionDays: retentionDays ?? this.retentionDays,
        animationEnabled: animationEnabled ?? this.animationEnabled,
        version: version ?? this.version,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  AvatarProfileRecord copyWithCompanion(AvatarProfilesCompanion data) {
    return AvatarProfileRecord(
      id: data.id.present ? data.id.value : this.id,
      mode: data.mode.present ? data.mode.value : this.mode,
      presetId: data.presetId.present ? data.presetId.value : this.presetId,
      modelAssetPath: data.modelAssetPath.present
          ? data.modelAssetPath.value
          : this.modelAssetPath,
      skinToneHex:
          data.skinToneHex.present ? data.skinToneHex.value : this.skinToneHex,
      hairStyle: data.hairStyle.present ? data.hairStyle.value : this.hairStyle,
      hairColorHex: data.hairColorHex.present
          ? data.hairColorHex.value
          : this.hairColorHex,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      photoMediaId: data.photoMediaId.present
          ? data.photoMediaId.value
          : this.photoMediaId,
      photoConsentGranted: data.photoConsentGranted.present
          ? data.photoConsentGranted.value
          : this.photoConsentGranted,
      photoConsentAt: data.photoConsentAt.present
          ? data.photoConsentAt.value
          : this.photoConsentAt,
      retentionDays: data.retentionDays.present
          ? data.retentionDays.value
          : this.retentionDays,
      animationEnabled: data.animationEnabled.present
          ? data.animationEnabled.value
          : this.animationEnabled,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AvatarProfileRecord(')
          ..write('id: $id, ')
          ..write('mode: $mode, ')
          ..write('presetId: $presetId, ')
          ..write('modelAssetPath: $modelAssetPath, ')
          ..write('skinToneHex: $skinToneHex, ')
          ..write('hairStyle: $hairStyle, ')
          ..write('hairColorHex: $hairColorHex, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('photoMediaId: $photoMediaId, ')
          ..write('photoConsentGranted: $photoConsentGranted, ')
          ..write('photoConsentAt: $photoConsentAt, ')
          ..write('retentionDays: $retentionDays, ')
          ..write('animationEnabled: $animationEnabled, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      mode,
      presetId,
      modelAssetPath,
      skinToneHex,
      hairStyle,
      hairColorHex,
      heightCm,
      weightKg,
      photoMediaId,
      photoConsentGranted,
      photoConsentAt,
      retentionDays,
      animationEnabled,
      version,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AvatarProfileRecord &&
          other.id == this.id &&
          other.mode == this.mode &&
          other.presetId == this.presetId &&
          other.modelAssetPath == this.modelAssetPath &&
          other.skinToneHex == this.skinToneHex &&
          other.hairStyle == this.hairStyle &&
          other.hairColorHex == this.hairColorHex &&
          other.heightCm == this.heightCm &&
          other.weightKg == this.weightKg &&
          other.photoMediaId == this.photoMediaId &&
          other.photoConsentGranted == this.photoConsentGranted &&
          other.photoConsentAt == this.photoConsentAt &&
          other.retentionDays == this.retentionDays &&
          other.animationEnabled == this.animationEnabled &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class AvatarProfilesCompanion extends UpdateCompanion<AvatarProfileRecord> {
  final Value<String> id;
  final Value<String> mode;
  final Value<String> presetId;
  final Value<String> modelAssetPath;
  final Value<String> skinToneHex;
  final Value<String> hairStyle;
  final Value<String> hairColorHex;
  final Value<int> heightCm;
  final Value<int> weightKg;
  final Value<String?> photoMediaId;
  final Value<bool> photoConsentGranted;
  final Value<DateTime?> photoConsentAt;
  final Value<int> retentionDays;
  final Value<bool> animationEnabled;
  final Value<int> version;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const AvatarProfilesCompanion({
    this.id = const Value.absent(),
    this.mode = const Value.absent(),
    this.presetId = const Value.absent(),
    this.modelAssetPath = const Value.absent(),
    this.skinToneHex = const Value.absent(),
    this.hairStyle = const Value.absent(),
    this.hairColorHex = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.photoMediaId = const Value.absent(),
    this.photoConsentGranted = const Value.absent(),
    this.photoConsentAt = const Value.absent(),
    this.retentionDays = const Value.absent(),
    this.animationEnabled = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AvatarProfilesCompanion.insert({
    required String id,
    this.mode = const Value.absent(),
    this.presetId = const Value.absent(),
    this.modelAssetPath = const Value.absent(),
    this.skinToneHex = const Value.absent(),
    this.hairStyle = const Value.absent(),
    this.hairColorHex = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.photoMediaId = const Value.absent(),
    this.photoConsentGranted = const Value.absent(),
    this.photoConsentAt = const Value.absent(),
    this.retentionDays = const Value.absent(),
    this.animationEnabled = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<AvatarProfileRecord> custom({
    Expression<String>? id,
    Expression<String>? mode,
    Expression<String>? presetId,
    Expression<String>? modelAssetPath,
    Expression<String>? skinToneHex,
    Expression<String>? hairStyle,
    Expression<String>? hairColorHex,
    Expression<int>? heightCm,
    Expression<int>? weightKg,
    Expression<String>? photoMediaId,
    Expression<bool>? photoConsentGranted,
    Expression<DateTime>? photoConsentAt,
    Expression<int>? retentionDays,
    Expression<bool>? animationEnabled,
    Expression<int>? version,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mode != null) 'mode': mode,
      if (presetId != null) 'preset_id': presetId,
      if (modelAssetPath != null) 'model_asset_path': modelAssetPath,
      if (skinToneHex != null) 'skin_tone_hex': skinToneHex,
      if (hairStyle != null) 'hair_style': hairStyle,
      if (hairColorHex != null) 'hair_color_hex': hairColorHex,
      if (heightCm != null) 'height_cm': heightCm,
      if (weightKg != null) 'weight_kg': weightKg,
      if (photoMediaId != null) 'photo_media_id': photoMediaId,
      if (photoConsentGranted != null)
        'photo_consent_granted': photoConsentGranted,
      if (photoConsentAt != null) 'photo_consent_at': photoConsentAt,
      if (retentionDays != null) 'retention_days': retentionDays,
      if (animationEnabled != null) 'animation_enabled': animationEnabled,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AvatarProfilesCompanion copyWith(
      {Value<String>? id,
      Value<String>? mode,
      Value<String>? presetId,
      Value<String>? modelAssetPath,
      Value<String>? skinToneHex,
      Value<String>? hairStyle,
      Value<String>? hairColorHex,
      Value<int>? heightCm,
      Value<int>? weightKg,
      Value<String?>? photoMediaId,
      Value<bool>? photoConsentGranted,
      Value<DateTime?>? photoConsentAt,
      Value<int>? retentionDays,
      Value<bool>? animationEnabled,
      Value<int>? version,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return AvatarProfilesCompanion(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      presetId: presetId ?? this.presetId,
      modelAssetPath: modelAssetPath ?? this.modelAssetPath,
      skinToneHex: skinToneHex ?? this.skinToneHex,
      hairStyle: hairStyle ?? this.hairStyle,
      hairColorHex: hairColorHex ?? this.hairColorHex,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      photoMediaId: photoMediaId ?? this.photoMediaId,
      photoConsentGranted: photoConsentGranted ?? this.photoConsentGranted,
      photoConsentAt: photoConsentAt ?? this.photoConsentAt,
      retentionDays: retentionDays ?? this.retentionDays,
      animationEnabled: animationEnabled ?? this.animationEnabled,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (presetId.present) {
      map['preset_id'] = Variable<String>(presetId.value);
    }
    if (modelAssetPath.present) {
      map['model_asset_path'] = Variable<String>(modelAssetPath.value);
    }
    if (skinToneHex.present) {
      map['skin_tone_hex'] = Variable<String>(skinToneHex.value);
    }
    if (hairStyle.present) {
      map['hair_style'] = Variable<String>(hairStyle.value);
    }
    if (hairColorHex.present) {
      map['hair_color_hex'] = Variable<String>(hairColorHex.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<int>(heightCm.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<int>(weightKg.value);
    }
    if (photoMediaId.present) {
      map['photo_media_id'] = Variable<String>(photoMediaId.value);
    }
    if (photoConsentGranted.present) {
      map['photo_consent_granted'] = Variable<bool>(photoConsentGranted.value);
    }
    if (photoConsentAt.present) {
      map['photo_consent_at'] = Variable<DateTime>(photoConsentAt.value);
    }
    if (retentionDays.present) {
      map['retention_days'] = Variable<int>(retentionDays.value);
    }
    if (animationEnabled.present) {
      map['animation_enabled'] = Variable<bool>(animationEnabled.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AvatarProfilesCompanion(')
          ..write('id: $id, ')
          ..write('mode: $mode, ')
          ..write('presetId: $presetId, ')
          ..write('modelAssetPath: $modelAssetPath, ')
          ..write('skinToneHex: $skinToneHex, ')
          ..write('hairStyle: $hairStyle, ')
          ..write('hairColorHex: $hairColorHex, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('photoMediaId: $photoMediaId, ')
          ..write('photoConsentGranted: $photoConsentGranted, ')
          ..write('photoConsentAt: $photoConsentAt, ')
          ..write('retentionDays: $retentionDays, ')
          ..write('animationEnabled: $animationEnabled, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PackingListsTable extends PackingLists
    with TableInfo<$PackingListsTable, PackingListRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PackingListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _destinationMeta =
      const VerificationMeta('destination');
  @override
  late final GeneratedColumn<String> destination = GeneratedColumn<String>(
      'destination', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _originLocationIdMeta =
      const VerificationMeta('originLocationId');
  @override
  late final GeneratedColumn<String> originLocationId = GeneratedColumn<String>(
      'origin_location_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _destinationLocationIdMeta =
      const VerificationMeta('destinationLocationId');
  @override
  late final GeneratedColumn<String> destinationLocationId =
      GeneratedColumn<String>('destination_location_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
      'end_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('active'));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        destination,
        originLocationId,
        destinationLocationId,
        startDate,
        endDate,
        status,
        notes,
        version,
        syncState,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'packing_lists';
  @override
  VerificationContext validateIntegrity(Insertable<PackingListRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('destination')) {
      context.handle(
          _destinationMeta,
          destination.isAcceptableOrUnknown(
              data['destination']!, _destinationMeta));
    }
    if (data.containsKey('origin_location_id')) {
      context.handle(
          _originLocationIdMeta,
          originLocationId.isAcceptableOrUnknown(
              data['origin_location_id']!, _originLocationIdMeta));
    }
    if (data.containsKey('destination_location_id')) {
      context.handle(
          _destinationLocationIdMeta,
          destinationLocationId.isAcceptableOrUnknown(
              data['destination_location_id']!, _destinationLocationIdMeta));
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PackingListRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PackingListRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      destination: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}destination']),
      originLocationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}origin_location_id']),
      destinationLocationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}destination_location_id']),
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date']),
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}end_date']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $PackingListsTable createAlias(String alias) {
    return $PackingListsTable(attachedDatabase, alias);
  }
}

class PackingListRecord extends DataClass
    implements Insertable<PackingListRecord> {
  final String id;
  final String name;
  final String? destination;
  final String? originLocationId;
  final String? destinationLocationId;
  final String? startDate;
  final String? endDate;
  final String status;
  final String? notes;
  final int version;
  final String syncState;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const PackingListRecord(
      {required this.id,
      required this.name,
      this.destination,
      this.originLocationId,
      this.destinationLocationId,
      this.startDate,
      this.endDate,
      required this.status,
      this.notes,
      required this.version,
      required this.syncState,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || destination != null) {
      map['destination'] = Variable<String>(destination);
    }
    if (!nullToAbsent || originLocationId != null) {
      map['origin_location_id'] = Variable<String>(originLocationId);
    }
    if (!nullToAbsent || destinationLocationId != null) {
      map['destination_location_id'] = Variable<String>(destinationLocationId);
    }
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(startDate);
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['version'] = Variable<int>(version);
    map['sync_state'] = Variable<String>(syncState);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PackingListsCompanion toCompanion(bool nullToAbsent) {
    return PackingListsCompanion(
      id: Value(id),
      name: Value(name),
      destination: destination == null && nullToAbsent
          ? const Value.absent()
          : Value(destination),
      originLocationId: originLocationId == null && nullToAbsent
          ? const Value.absent()
          : Value(originLocationId),
      destinationLocationId: destinationLocationId == null && nullToAbsent
          ? const Value.absent()
          : Value(destinationLocationId),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      status: Value(status),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      version: Value(version),
      syncState: Value(syncState),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PackingListRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PackingListRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      destination: serializer.fromJson<String?>(json['destination']),
      originLocationId: serializer.fromJson<String?>(json['originLocationId']),
      destinationLocationId:
          serializer.fromJson<String?>(json['destinationLocationId']),
      startDate: serializer.fromJson<String?>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      version: serializer.fromJson<int>(json['version']),
      syncState: serializer.fromJson<String>(json['syncState']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'destination': serializer.toJson<String?>(destination),
      'originLocationId': serializer.toJson<String?>(originLocationId),
      'destinationLocationId':
          serializer.toJson<String?>(destinationLocationId),
      'startDate': serializer.toJson<String?>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'version': serializer.toJson<int>(version),
      'syncState': serializer.toJson<String>(syncState),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PackingListRecord copyWith(
          {String? id,
          String? name,
          Value<String?> destination = const Value.absent(),
          Value<String?> originLocationId = const Value.absent(),
          Value<String?> destinationLocationId = const Value.absent(),
          Value<String?> startDate = const Value.absent(),
          Value<String?> endDate = const Value.absent(),
          String? status,
          Value<String?> notes = const Value.absent(),
          int? version,
          String? syncState,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      PackingListRecord(
        id: id ?? this.id,
        name: name ?? this.name,
        destination: destination.present ? destination.value : this.destination,
        originLocationId: originLocationId.present
            ? originLocationId.value
            : this.originLocationId,
        destinationLocationId: destinationLocationId.present
            ? destinationLocationId.value
            : this.destinationLocationId,
        startDate: startDate.present ? startDate.value : this.startDate,
        endDate: endDate.present ? endDate.value : this.endDate,
        status: status ?? this.status,
        notes: notes.present ? notes.value : this.notes,
        version: version ?? this.version,
        syncState: syncState ?? this.syncState,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  PackingListRecord copyWithCompanion(PackingListsCompanion data) {
    return PackingListRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      destination:
          data.destination.present ? data.destination.value : this.destination,
      originLocationId: data.originLocationId.present
          ? data.originLocationId.value
          : this.originLocationId,
      destinationLocationId: data.destinationLocationId.present
          ? data.destinationLocationId.value
          : this.destinationLocationId,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      version: data.version.present ? data.version.value : this.version,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PackingListRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('destination: $destination, ')
          ..write('originLocationId: $originLocationId, ')
          ..write('destinationLocationId: $destinationLocationId, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      destination,
      originLocationId,
      destinationLocationId,
      startDate,
      endDate,
      status,
      notes,
      version,
      syncState,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PackingListRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.destination == this.destination &&
          other.originLocationId == this.originLocationId &&
          other.destinationLocationId == this.destinationLocationId &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.version == this.version &&
          other.syncState == this.syncState &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PackingListsCompanion extends UpdateCompanion<PackingListRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> destination;
  final Value<String?> originLocationId;
  final Value<String?> destinationLocationId;
  final Value<String?> startDate;
  final Value<String?> endDate;
  final Value<String> status;
  final Value<String?> notes;
  final Value<int> version;
  final Value<String> syncState;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PackingListsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.destination = const Value.absent(),
    this.originLocationId = const Value.absent(),
    this.destinationLocationId = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PackingListsCompanion.insert({
    required String id,
    required String name,
    this.destination = const Value.absent(),
    this.originLocationId = const Value.absent(),
    this.destinationLocationId = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name);
  static Insertable<PackingListRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? destination,
    Expression<String>? originLocationId,
    Expression<String>? destinationLocationId,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<int>? version,
    Expression<String>? syncState,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (destination != null) 'destination': destination,
      if (originLocationId != null) 'origin_location_id': originLocationId,
      if (destinationLocationId != null)
        'destination_location_id': destinationLocationId,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (version != null) 'version': version,
      if (syncState != null) 'sync_state': syncState,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PackingListsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? destination,
      Value<String?>? originLocationId,
      Value<String?>? destinationLocationId,
      Value<String?>? startDate,
      Value<String?>? endDate,
      Value<String>? status,
      Value<String?>? notes,
      Value<int>? version,
      Value<String>? syncState,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return PackingListsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      destination: destination ?? this.destination,
      originLocationId: originLocationId ?? this.originLocationId,
      destinationLocationId:
          destinationLocationId ?? this.destinationLocationId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      version: version ?? this.version,
      syncState: syncState ?? this.syncState,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (destination.present) {
      map['destination'] = Variable<String>(destination.value);
    }
    if (originLocationId.present) {
      map['origin_location_id'] = Variable<String>(originLocationId.value);
    }
    if (destinationLocationId.present) {
      map['destination_location_id'] =
          Variable<String>(destinationLocationId.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PackingListsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('destination: $destination, ')
          ..write('originLocationId: $originLocationId, ')
          ..write('destinationLocationId: $destinationLocationId, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PackingItemsTable extends PackingItems
    with TableInfo<$PackingItemsTable, PackingItemRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PackingItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _packingListIdMeta =
      const VerificationMeta('packingListId');
  @override
  late final GeneratedColumn<String> packingListId = GeneratedColumn<String>(
      'packing_list_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _clothingItemIdMeta =
      const VerificationMeta('clothingItemId');
  @override
  late final GeneratedColumn<String> clothingItemId = GeneratedColumn<String>(
      'clothing_item_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isPackedMeta =
      const VerificationMeta('isPacked');
  @override
  late final GeneratedColumn<bool> isPacked = GeneratedColumn<bool>(
      'is_packed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_packed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _packedAtMeta =
      const VerificationMeta('packedAt');
  @override
  late final GeneratedColumn<DateTime> packedAt = GeneratedColumn<DateTime>(
      'packed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _originalLocationIdMeta =
      const VerificationMeta('originalLocationId');
  @override
  late final GeneratedColumn<String> originalLocationId =
      GeneratedColumn<String>('original_location_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _returnedAtMeta =
      const VerificationMeta('returnedAt');
  @override
  late final GeneratedColumn<DateTime> returnedAt = GeneratedColumn<DateTime>(
      'returned_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        packingListId,
        clothingItemId,
        isPacked,
        packedAt,
        originalLocationId,
        returnedAt,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'packing_items';
  @override
  VerificationContext validateIntegrity(Insertable<PackingItemRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('packing_list_id')) {
      context.handle(
          _packingListIdMeta,
          packingListId.isAcceptableOrUnknown(
              data['packing_list_id']!, _packingListIdMeta));
    } else if (isInserting) {
      context.missing(_packingListIdMeta);
    }
    if (data.containsKey('clothing_item_id')) {
      context.handle(
          _clothingItemIdMeta,
          clothingItemId.isAcceptableOrUnknown(
              data['clothing_item_id']!, _clothingItemIdMeta));
    } else if (isInserting) {
      context.missing(_clothingItemIdMeta);
    }
    if (data.containsKey('is_packed')) {
      context.handle(_isPackedMeta,
          isPacked.isAcceptableOrUnknown(data['is_packed']!, _isPackedMeta));
    }
    if (data.containsKey('packed_at')) {
      context.handle(_packedAtMeta,
          packedAt.isAcceptableOrUnknown(data['packed_at']!, _packedAtMeta));
    }
    if (data.containsKey('original_location_id')) {
      context.handle(
          _originalLocationIdMeta,
          originalLocationId.isAcceptableOrUnknown(
              data['original_location_id']!, _originalLocationIdMeta));
    }
    if (data.containsKey('returned_at')) {
      context.handle(
          _returnedAtMeta,
          returnedAt.isAcceptableOrUnknown(
              data['returned_at']!, _returnedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PackingItemRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PackingItemRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      packingListId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}packing_list_id'])!,
      clothingItemId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}clothing_item_id'])!,
      isPacked: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_packed'])!,
      packedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}packed_at']),
      originalLocationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}original_location_id']),
      returnedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}returned_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $PackingItemsTable createAlias(String alias) {
    return $PackingItemsTable(attachedDatabase, alias);
  }
}

class PackingItemRecord extends DataClass
    implements Insertable<PackingItemRecord> {
  final String id;
  final String packingListId;
  final String clothingItemId;
  final bool isPacked;
  final DateTime? packedAt;
  final String? originalLocationId;
  final DateTime? returnedAt;
  final DateTime createdAt;
  const PackingItemRecord(
      {required this.id,
      required this.packingListId,
      required this.clothingItemId,
      required this.isPacked,
      this.packedAt,
      this.originalLocationId,
      this.returnedAt,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['packing_list_id'] = Variable<String>(packingListId);
    map['clothing_item_id'] = Variable<String>(clothingItemId);
    map['is_packed'] = Variable<bool>(isPacked);
    if (!nullToAbsent || packedAt != null) {
      map['packed_at'] = Variable<DateTime>(packedAt);
    }
    if (!nullToAbsent || originalLocationId != null) {
      map['original_location_id'] = Variable<String>(originalLocationId);
    }
    if (!nullToAbsent || returnedAt != null) {
      map['returned_at'] = Variable<DateTime>(returnedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PackingItemsCompanion toCompanion(bool nullToAbsent) {
    return PackingItemsCompanion(
      id: Value(id),
      packingListId: Value(packingListId),
      clothingItemId: Value(clothingItemId),
      isPacked: Value(isPacked),
      packedAt: packedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(packedAt),
      originalLocationId: originalLocationId == null && nullToAbsent
          ? const Value.absent()
          : Value(originalLocationId),
      returnedAt: returnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(returnedAt),
      createdAt: Value(createdAt),
    );
  }

  factory PackingItemRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PackingItemRecord(
      id: serializer.fromJson<String>(json['id']),
      packingListId: serializer.fromJson<String>(json['packingListId']),
      clothingItemId: serializer.fromJson<String>(json['clothingItemId']),
      isPacked: serializer.fromJson<bool>(json['isPacked']),
      packedAt: serializer.fromJson<DateTime?>(json['packedAt']),
      originalLocationId:
          serializer.fromJson<String?>(json['originalLocationId']),
      returnedAt: serializer.fromJson<DateTime?>(json['returnedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'packingListId': serializer.toJson<String>(packingListId),
      'clothingItemId': serializer.toJson<String>(clothingItemId),
      'isPacked': serializer.toJson<bool>(isPacked),
      'packedAt': serializer.toJson<DateTime?>(packedAt),
      'originalLocationId': serializer.toJson<String?>(originalLocationId),
      'returnedAt': serializer.toJson<DateTime?>(returnedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PackingItemRecord copyWith(
          {String? id,
          String? packingListId,
          String? clothingItemId,
          bool? isPacked,
          Value<DateTime?> packedAt = const Value.absent(),
          Value<String?> originalLocationId = const Value.absent(),
          Value<DateTime?> returnedAt = const Value.absent(),
          DateTime? createdAt}) =>
      PackingItemRecord(
        id: id ?? this.id,
        packingListId: packingListId ?? this.packingListId,
        clothingItemId: clothingItemId ?? this.clothingItemId,
        isPacked: isPacked ?? this.isPacked,
        packedAt: packedAt.present ? packedAt.value : this.packedAt,
        originalLocationId: originalLocationId.present
            ? originalLocationId.value
            : this.originalLocationId,
        returnedAt: returnedAt.present ? returnedAt.value : this.returnedAt,
        createdAt: createdAt ?? this.createdAt,
      );
  PackingItemRecord copyWithCompanion(PackingItemsCompanion data) {
    return PackingItemRecord(
      id: data.id.present ? data.id.value : this.id,
      packingListId: data.packingListId.present
          ? data.packingListId.value
          : this.packingListId,
      clothingItemId: data.clothingItemId.present
          ? data.clothingItemId.value
          : this.clothingItemId,
      isPacked: data.isPacked.present ? data.isPacked.value : this.isPacked,
      packedAt: data.packedAt.present ? data.packedAt.value : this.packedAt,
      originalLocationId: data.originalLocationId.present
          ? data.originalLocationId.value
          : this.originalLocationId,
      returnedAt:
          data.returnedAt.present ? data.returnedAt.value : this.returnedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PackingItemRecord(')
          ..write('id: $id, ')
          ..write('packingListId: $packingListId, ')
          ..write('clothingItemId: $clothingItemId, ')
          ..write('isPacked: $isPacked, ')
          ..write('packedAt: $packedAt, ')
          ..write('originalLocationId: $originalLocationId, ')
          ..write('returnedAt: $returnedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, packingListId, clothingItemId, isPacked,
      packedAt, originalLocationId, returnedAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PackingItemRecord &&
          other.id == this.id &&
          other.packingListId == this.packingListId &&
          other.clothingItemId == this.clothingItemId &&
          other.isPacked == this.isPacked &&
          other.packedAt == this.packedAt &&
          other.originalLocationId == this.originalLocationId &&
          other.returnedAt == this.returnedAt &&
          other.createdAt == this.createdAt);
}

class PackingItemsCompanion extends UpdateCompanion<PackingItemRecord> {
  final Value<String> id;
  final Value<String> packingListId;
  final Value<String> clothingItemId;
  final Value<bool> isPacked;
  final Value<DateTime?> packedAt;
  final Value<String?> originalLocationId;
  final Value<DateTime?> returnedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PackingItemsCompanion({
    this.id = const Value.absent(),
    this.packingListId = const Value.absent(),
    this.clothingItemId = const Value.absent(),
    this.isPacked = const Value.absent(),
    this.packedAt = const Value.absent(),
    this.originalLocationId = const Value.absent(),
    this.returnedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PackingItemsCompanion.insert({
    required String id,
    required String packingListId,
    required String clothingItemId,
    this.isPacked = const Value.absent(),
    this.packedAt = const Value.absent(),
    this.originalLocationId = const Value.absent(),
    this.returnedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        packingListId = Value(packingListId),
        clothingItemId = Value(clothingItemId);
  static Insertable<PackingItemRecord> custom({
    Expression<String>? id,
    Expression<String>? packingListId,
    Expression<String>? clothingItemId,
    Expression<bool>? isPacked,
    Expression<DateTime>? packedAt,
    Expression<String>? originalLocationId,
    Expression<DateTime>? returnedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (packingListId != null) 'packing_list_id': packingListId,
      if (clothingItemId != null) 'clothing_item_id': clothingItemId,
      if (isPacked != null) 'is_packed': isPacked,
      if (packedAt != null) 'packed_at': packedAt,
      if (originalLocationId != null)
        'original_location_id': originalLocationId,
      if (returnedAt != null) 'returned_at': returnedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PackingItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? packingListId,
      Value<String>? clothingItemId,
      Value<bool>? isPacked,
      Value<DateTime?>? packedAt,
      Value<String?>? originalLocationId,
      Value<DateTime?>? returnedAt,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return PackingItemsCompanion(
      id: id ?? this.id,
      packingListId: packingListId ?? this.packingListId,
      clothingItemId: clothingItemId ?? this.clothingItemId,
      isPacked: isPacked ?? this.isPacked,
      packedAt: packedAt ?? this.packedAt,
      originalLocationId: originalLocationId ?? this.originalLocationId,
      returnedAt: returnedAt ?? this.returnedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (packingListId.present) {
      map['packing_list_id'] = Variable<String>(packingListId.value);
    }
    if (clothingItemId.present) {
      map['clothing_item_id'] = Variable<String>(clothingItemId.value);
    }
    if (isPacked.present) {
      map['is_packed'] = Variable<bool>(isPacked.value);
    }
    if (packedAt.present) {
      map['packed_at'] = Variable<DateTime>(packedAt.value);
    }
    if (originalLocationId.present) {
      map['original_location_id'] = Variable<String>(originalLocationId.value);
    }
    if (returnedAt.present) {
      map['returned_at'] = Variable<DateTime>(returnedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PackingItemsCompanion(')
          ..write('id: $id, ')
          ..write('packingListId: $packingListId, ')
          ..write('clothingItemId: $clothingItemId, ')
          ..write('isPacked: $isPacked, ')
          ..write('packedAt: $packedAt, ')
          ..write('originalLocationId: $originalLocationId, ')
          ..write('returnedAt: $returnedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClothingMovementsTable extends ClothingMovements
    with TableInfo<$ClothingMovementsTable, ClothingMovementRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClothingMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _clothingItemIdMeta =
      const VerificationMeta('clothingItemId');
  @override
  late final GeneratedColumn<String> clothingItemId = GeneratedColumn<String>(
      'clothing_item_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fromLocationIdMeta =
      const VerificationMeta('fromLocationId');
  @override
  late final GeneratedColumn<String> fromLocationId = GeneratedColumn<String>(
      'from_location_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _toLocationIdMeta =
      const VerificationMeta('toLocationId');
  @override
  late final GeneratedColumn<String> toLocationId = GeneratedColumn<String>(
      'to_location_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _packingListIdMeta =
      const VerificationMeta('packingListId');
  @override
  late final GeneratedColumn<String> packingListId = GeneratedColumn<String>(
      'packing_list_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
      'reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _movedAtMeta =
      const VerificationMeta('movedAt');
  @override
  late final GeneratedColumn<DateTime> movedAt = GeneratedColumn<DateTime>(
      'moved_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        clothingItemId,
        fromLocationId,
        toLocationId,
        packingListId,
        reason,
        movedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clothing_movements';
  @override
  VerificationContext validateIntegrity(
      Insertable<ClothingMovementRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('clothing_item_id')) {
      context.handle(
          _clothingItemIdMeta,
          clothingItemId.isAcceptableOrUnknown(
              data['clothing_item_id']!, _clothingItemIdMeta));
    } else if (isInserting) {
      context.missing(_clothingItemIdMeta);
    }
    if (data.containsKey('from_location_id')) {
      context.handle(
          _fromLocationIdMeta,
          fromLocationId.isAcceptableOrUnknown(
              data['from_location_id']!, _fromLocationIdMeta));
    }
    if (data.containsKey('to_location_id')) {
      context.handle(
          _toLocationIdMeta,
          toLocationId.isAcceptableOrUnknown(
              data['to_location_id']!, _toLocationIdMeta));
    }
    if (data.containsKey('packing_list_id')) {
      context.handle(
          _packingListIdMeta,
          packingListId.isAcceptableOrUnknown(
              data['packing_list_id']!, _packingListIdMeta));
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta,
          reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    }
    if (data.containsKey('moved_at')) {
      context.handle(_movedAtMeta,
          movedAt.isAcceptableOrUnknown(data['moved_at']!, _movedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClothingMovementRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClothingMovementRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      clothingItemId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}clothing_item_id'])!,
      fromLocationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}from_location_id']),
      toLocationId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}to_location_id']),
      packingListId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}packing_list_id']),
      reason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reason']),
      movedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}moved_at'])!,
    );
  }

  @override
  $ClothingMovementsTable createAlias(String alias) {
    return $ClothingMovementsTable(attachedDatabase, alias);
  }
}

class ClothingMovementRecord extends DataClass
    implements Insertable<ClothingMovementRecord> {
  final String id;
  final String clothingItemId;
  final String? fromLocationId;
  final String? toLocationId;
  final String? packingListId;
  final String? reason;
  final DateTime movedAt;
  const ClothingMovementRecord(
      {required this.id,
      required this.clothingItemId,
      this.fromLocationId,
      this.toLocationId,
      this.packingListId,
      this.reason,
      required this.movedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['clothing_item_id'] = Variable<String>(clothingItemId);
    if (!nullToAbsent || fromLocationId != null) {
      map['from_location_id'] = Variable<String>(fromLocationId);
    }
    if (!nullToAbsent || toLocationId != null) {
      map['to_location_id'] = Variable<String>(toLocationId);
    }
    if (!nullToAbsent || packingListId != null) {
      map['packing_list_id'] = Variable<String>(packingListId);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['moved_at'] = Variable<DateTime>(movedAt);
    return map;
  }

  ClothingMovementsCompanion toCompanion(bool nullToAbsent) {
    return ClothingMovementsCompanion(
      id: Value(id),
      clothingItemId: Value(clothingItemId),
      fromLocationId: fromLocationId == null && nullToAbsent
          ? const Value.absent()
          : Value(fromLocationId),
      toLocationId: toLocationId == null && nullToAbsent
          ? const Value.absent()
          : Value(toLocationId),
      packingListId: packingListId == null && nullToAbsent
          ? const Value.absent()
          : Value(packingListId),
      reason:
          reason == null && nullToAbsent ? const Value.absent() : Value(reason),
      movedAt: Value(movedAt),
    );
  }

  factory ClothingMovementRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClothingMovementRecord(
      id: serializer.fromJson<String>(json['id']),
      clothingItemId: serializer.fromJson<String>(json['clothingItemId']),
      fromLocationId: serializer.fromJson<String?>(json['fromLocationId']),
      toLocationId: serializer.fromJson<String?>(json['toLocationId']),
      packingListId: serializer.fromJson<String?>(json['packingListId']),
      reason: serializer.fromJson<String?>(json['reason']),
      movedAt: serializer.fromJson<DateTime>(json['movedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'clothingItemId': serializer.toJson<String>(clothingItemId),
      'fromLocationId': serializer.toJson<String?>(fromLocationId),
      'toLocationId': serializer.toJson<String?>(toLocationId),
      'packingListId': serializer.toJson<String?>(packingListId),
      'reason': serializer.toJson<String?>(reason),
      'movedAt': serializer.toJson<DateTime>(movedAt),
    };
  }

  ClothingMovementRecord copyWith(
          {String? id,
          String? clothingItemId,
          Value<String?> fromLocationId = const Value.absent(),
          Value<String?> toLocationId = const Value.absent(),
          Value<String?> packingListId = const Value.absent(),
          Value<String?> reason = const Value.absent(),
          DateTime? movedAt}) =>
      ClothingMovementRecord(
        id: id ?? this.id,
        clothingItemId: clothingItemId ?? this.clothingItemId,
        fromLocationId:
            fromLocationId.present ? fromLocationId.value : this.fromLocationId,
        toLocationId:
            toLocationId.present ? toLocationId.value : this.toLocationId,
        packingListId:
            packingListId.present ? packingListId.value : this.packingListId,
        reason: reason.present ? reason.value : this.reason,
        movedAt: movedAt ?? this.movedAt,
      );
  ClothingMovementRecord copyWithCompanion(ClothingMovementsCompanion data) {
    return ClothingMovementRecord(
      id: data.id.present ? data.id.value : this.id,
      clothingItemId: data.clothingItemId.present
          ? data.clothingItemId.value
          : this.clothingItemId,
      fromLocationId: data.fromLocationId.present
          ? data.fromLocationId.value
          : this.fromLocationId,
      toLocationId: data.toLocationId.present
          ? data.toLocationId.value
          : this.toLocationId,
      packingListId: data.packingListId.present
          ? data.packingListId.value
          : this.packingListId,
      reason: data.reason.present ? data.reason.value : this.reason,
      movedAt: data.movedAt.present ? data.movedAt.value : this.movedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClothingMovementRecord(')
          ..write('id: $id, ')
          ..write('clothingItemId: $clothingItemId, ')
          ..write('fromLocationId: $fromLocationId, ')
          ..write('toLocationId: $toLocationId, ')
          ..write('packingListId: $packingListId, ')
          ..write('reason: $reason, ')
          ..write('movedAt: $movedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, clothingItemId, fromLocationId,
      toLocationId, packingListId, reason, movedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClothingMovementRecord &&
          other.id == this.id &&
          other.clothingItemId == this.clothingItemId &&
          other.fromLocationId == this.fromLocationId &&
          other.toLocationId == this.toLocationId &&
          other.packingListId == this.packingListId &&
          other.reason == this.reason &&
          other.movedAt == this.movedAt);
}

class ClothingMovementsCompanion
    extends UpdateCompanion<ClothingMovementRecord> {
  final Value<String> id;
  final Value<String> clothingItemId;
  final Value<String?> fromLocationId;
  final Value<String?> toLocationId;
  final Value<String?> packingListId;
  final Value<String?> reason;
  final Value<DateTime> movedAt;
  final Value<int> rowid;
  const ClothingMovementsCompanion({
    this.id = const Value.absent(),
    this.clothingItemId = const Value.absent(),
    this.fromLocationId = const Value.absent(),
    this.toLocationId = const Value.absent(),
    this.packingListId = const Value.absent(),
    this.reason = const Value.absent(),
    this.movedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClothingMovementsCompanion.insert({
    required String id,
    required String clothingItemId,
    this.fromLocationId = const Value.absent(),
    this.toLocationId = const Value.absent(),
    this.packingListId = const Value.absent(),
    this.reason = const Value.absent(),
    this.movedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        clothingItemId = Value(clothingItemId);
  static Insertable<ClothingMovementRecord> custom({
    Expression<String>? id,
    Expression<String>? clothingItemId,
    Expression<String>? fromLocationId,
    Expression<String>? toLocationId,
    Expression<String>? packingListId,
    Expression<String>? reason,
    Expression<DateTime>? movedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clothingItemId != null) 'clothing_item_id': clothingItemId,
      if (fromLocationId != null) 'from_location_id': fromLocationId,
      if (toLocationId != null) 'to_location_id': toLocationId,
      if (packingListId != null) 'packing_list_id': packingListId,
      if (reason != null) 'reason': reason,
      if (movedAt != null) 'moved_at': movedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClothingMovementsCompanion copyWith(
      {Value<String>? id,
      Value<String>? clothingItemId,
      Value<String?>? fromLocationId,
      Value<String?>? toLocationId,
      Value<String?>? packingListId,
      Value<String?>? reason,
      Value<DateTime>? movedAt,
      Value<int>? rowid}) {
    return ClothingMovementsCompanion(
      id: id ?? this.id,
      clothingItemId: clothingItemId ?? this.clothingItemId,
      fromLocationId: fromLocationId ?? this.fromLocationId,
      toLocationId: toLocationId ?? this.toLocationId,
      packingListId: packingListId ?? this.packingListId,
      reason: reason ?? this.reason,
      movedAt: movedAt ?? this.movedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (clothingItemId.present) {
      map['clothing_item_id'] = Variable<String>(clothingItemId.value);
    }
    if (fromLocationId.present) {
      map['from_location_id'] = Variable<String>(fromLocationId.value);
    }
    if (toLocationId.present) {
      map['to_location_id'] = Variable<String>(toLocationId.value);
    }
    if (packingListId.present) {
      map['packing_list_id'] = Variable<String>(packingListId.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (movedAt.present) {
      map['moved_at'] = Variable<DateTime>(movedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClothingMovementsCompanion(')
          ..write('id: $id, ')
          ..write('clothingItemId: $clothingItemId, ')
          ..write('fromLocationId: $fromLocationId, ')
          ..write('toLocationId: $toLocationId, ')
          ..write('packingListId: $packingListId, ')
          ..write('reason: $reason, ')
          ..write('movedAt: $movedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserPreferencesTable extends UserPreferences
    with TableInfo<$UserPreferencesTable, UserPreferencesRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _themeModeMeta =
      const VerificationMeta('themeMode');
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
      'theme_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('dark'));
  static const VerificationMeta _aiEnabledMeta =
      const VerificationMeta('aiEnabled');
  @override
  late final GeneratedColumn<bool> aiEnabled = GeneratedColumn<bool>(
      'ai_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("ai_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _aiSendPhotoConsentMeta =
      const VerificationMeta('aiSendPhotoConsent');
  @override
  late final GeneratedColumn<bool> aiSendPhotoConsent = GeneratedColumn<bool>(
      'ai_send_photo_consent', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("ai_send_photo_consent" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _aiWeatherEnabledMeta =
      const VerificationMeta('aiWeatherEnabled');
  @override
  late final GeneratedColumn<bool> aiWeatherEnabled = GeneratedColumn<bool>(
      'ai_weather_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("ai_weather_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
      'notifications_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("notifications_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
      'onboarding_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("onboarding_completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _privacyPolicyVersionMeta =
      const VerificationMeta('privacyPolicyVersion');
  @override
  late final GeneratedColumn<String> privacyPolicyVersion =
      GeneratedColumn<String>('privacy_policy_version', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('1.0.0'));
  static const VerificationMeta _tosVersionMeta =
      const VerificationMeta('tosVersion');
  @override
  late final GeneratedColumn<String> tosVersion = GeneratedColumn<String>(
      'tos_version', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('1.0.0'));
  static const VerificationMeta _consentUpdatedAtMeta =
      const VerificationMeta('consentUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> consentUpdatedAt =
      GeneratedColumn<DateTime>('consent_updated_at', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        key,
        themeMode,
        aiEnabled,
        aiSendPhotoConsent,
        aiWeatherEnabled,
        notificationsEnabled,
        onboardingCompleted,
        privacyPolicyVersion,
        tosVersion,
        consentUpdatedAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences';
  @override
  VerificationContext validateIntegrity(
      Insertable<UserPreferencesRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('theme_mode')) {
      context.handle(_themeModeMeta,
          themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta));
    }
    if (data.containsKey('ai_enabled')) {
      context.handle(_aiEnabledMeta,
          aiEnabled.isAcceptableOrUnknown(data['ai_enabled']!, _aiEnabledMeta));
    }
    if (data.containsKey('ai_send_photo_consent')) {
      context.handle(
          _aiSendPhotoConsentMeta,
          aiSendPhotoConsent.isAcceptableOrUnknown(
              data['ai_send_photo_consent']!, _aiSendPhotoConsentMeta));
    }
    if (data.containsKey('ai_weather_enabled')) {
      context.handle(
          _aiWeatherEnabledMeta,
          aiWeatherEnabled.isAcceptableOrUnknown(
              data['ai_weather_enabled']!, _aiWeatherEnabledMeta));
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
          _notificationsEnabledMeta,
          notificationsEnabled.isAcceptableOrUnknown(
              data['notifications_enabled']!, _notificationsEnabledMeta));
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
          _onboardingCompletedMeta,
          onboardingCompleted.isAcceptableOrUnknown(
              data['onboarding_completed']!, _onboardingCompletedMeta));
    }
    if (data.containsKey('privacy_policy_version')) {
      context.handle(
          _privacyPolicyVersionMeta,
          privacyPolicyVersion.isAcceptableOrUnknown(
              data['privacy_policy_version']!, _privacyPolicyVersionMeta));
    }
    if (data.containsKey('tos_version')) {
      context.handle(
          _tosVersionMeta,
          tosVersion.isAcceptableOrUnknown(
              data['tos_version']!, _tosVersionMeta));
    }
    if (data.containsKey('consent_updated_at')) {
      context.handle(
          _consentUpdatedAtMeta,
          consentUpdatedAt.isAcceptableOrUnknown(
              data['consent_updated_at']!, _consentUpdatedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  UserPreferencesRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPreferencesRecord(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      themeMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}theme_mode'])!,
      aiEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}ai_enabled'])!,
      aiSendPhotoConsent: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}ai_send_photo_consent'])!,
      aiWeatherEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}ai_weather_enabled'])!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}notifications_enabled'])!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}onboarding_completed'])!,
      privacyPolicyVersion: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}privacy_policy_version'])!,
      tosVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tos_version'])!,
      consentUpdatedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}consent_updated_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $UserPreferencesTable createAlias(String alias) {
    return $UserPreferencesTable(attachedDatabase, alias);
  }
}

class UserPreferencesRecord extends DataClass
    implements Insertable<UserPreferencesRecord> {
  final String key;
  final String themeMode;
  final bool aiEnabled;
  final bool aiSendPhotoConsent;
  final bool aiWeatherEnabled;
  final bool notificationsEnabled;
  final bool onboardingCompleted;
  final String privacyPolicyVersion;
  final String tosVersion;
  final DateTime consentUpdatedAt;
  final DateTime updatedAt;
  const UserPreferencesRecord(
      {required this.key,
      required this.themeMode,
      required this.aiEnabled,
      required this.aiSendPhotoConsent,
      required this.aiWeatherEnabled,
      required this.notificationsEnabled,
      required this.onboardingCompleted,
      required this.privacyPolicyVersion,
      required this.tosVersion,
      required this.consentUpdatedAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['theme_mode'] = Variable<String>(themeMode);
    map['ai_enabled'] = Variable<bool>(aiEnabled);
    map['ai_send_photo_consent'] = Variable<bool>(aiSendPhotoConsent);
    map['ai_weather_enabled'] = Variable<bool>(aiWeatherEnabled);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['privacy_policy_version'] = Variable<String>(privacyPolicyVersion);
    map['tos_version'] = Variable<String>(tosVersion);
    map['consent_updated_at'] = Variable<DateTime>(consentUpdatedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserPreferencesCompanion toCompanion(bool nullToAbsent) {
    return UserPreferencesCompanion(
      key: Value(key),
      themeMode: Value(themeMode),
      aiEnabled: Value(aiEnabled),
      aiSendPhotoConsent: Value(aiSendPhotoConsent),
      aiWeatherEnabled: Value(aiWeatherEnabled),
      notificationsEnabled: Value(notificationsEnabled),
      onboardingCompleted: Value(onboardingCompleted),
      privacyPolicyVersion: Value(privacyPolicyVersion),
      tosVersion: Value(tosVersion),
      consentUpdatedAt: Value(consentUpdatedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserPreferencesRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPreferencesRecord(
      key: serializer.fromJson<String>(json['key']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      aiEnabled: serializer.fromJson<bool>(json['aiEnabled']),
      aiSendPhotoConsent: serializer.fromJson<bool>(json['aiSendPhotoConsent']),
      aiWeatherEnabled: serializer.fromJson<bool>(json['aiWeatherEnabled']),
      notificationsEnabled:
          serializer.fromJson<bool>(json['notificationsEnabled']),
      onboardingCompleted:
          serializer.fromJson<bool>(json['onboardingCompleted']),
      privacyPolicyVersion:
          serializer.fromJson<String>(json['privacyPolicyVersion']),
      tosVersion: serializer.fromJson<String>(json['tosVersion']),
      consentUpdatedAt: serializer.fromJson<DateTime>(json['consentUpdatedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'themeMode': serializer.toJson<String>(themeMode),
      'aiEnabled': serializer.toJson<bool>(aiEnabled),
      'aiSendPhotoConsent': serializer.toJson<bool>(aiSendPhotoConsent),
      'aiWeatherEnabled': serializer.toJson<bool>(aiWeatherEnabled),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'privacyPolicyVersion': serializer.toJson<String>(privacyPolicyVersion),
      'tosVersion': serializer.toJson<String>(tosVersion),
      'consentUpdatedAt': serializer.toJson<DateTime>(consentUpdatedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserPreferencesRecord copyWith(
          {String? key,
          String? themeMode,
          bool? aiEnabled,
          bool? aiSendPhotoConsent,
          bool? aiWeatherEnabled,
          bool? notificationsEnabled,
          bool? onboardingCompleted,
          String? privacyPolicyVersion,
          String? tosVersion,
          DateTime? consentUpdatedAt,
          DateTime? updatedAt}) =>
      UserPreferencesRecord(
        key: key ?? this.key,
        themeMode: themeMode ?? this.themeMode,
        aiEnabled: aiEnabled ?? this.aiEnabled,
        aiSendPhotoConsent: aiSendPhotoConsent ?? this.aiSendPhotoConsent,
        aiWeatherEnabled: aiWeatherEnabled ?? this.aiWeatherEnabled,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
        privacyPolicyVersion: privacyPolicyVersion ?? this.privacyPolicyVersion,
        tosVersion: tosVersion ?? this.tosVersion,
        consentUpdatedAt: consentUpdatedAt ?? this.consentUpdatedAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  UserPreferencesRecord copyWithCompanion(UserPreferencesCompanion data) {
    return UserPreferencesRecord(
      key: data.key.present ? data.key.value : this.key,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      aiEnabled: data.aiEnabled.present ? data.aiEnabled.value : this.aiEnabled,
      aiSendPhotoConsent: data.aiSendPhotoConsent.present
          ? data.aiSendPhotoConsent.value
          : this.aiSendPhotoConsent,
      aiWeatherEnabled: data.aiWeatherEnabled.present
          ? data.aiWeatherEnabled.value
          : this.aiWeatherEnabled,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      privacyPolicyVersion: data.privacyPolicyVersion.present
          ? data.privacyPolicyVersion.value
          : this.privacyPolicyVersion,
      tosVersion:
          data.tosVersion.present ? data.tosVersion.value : this.tosVersion,
      consentUpdatedAt: data.consentUpdatedAt.present
          ? data.consentUpdatedAt.value
          : this.consentUpdatedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesRecord(')
          ..write('key: $key, ')
          ..write('themeMode: $themeMode, ')
          ..write('aiEnabled: $aiEnabled, ')
          ..write('aiSendPhotoConsent: $aiSendPhotoConsent, ')
          ..write('aiWeatherEnabled: $aiWeatherEnabled, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('privacyPolicyVersion: $privacyPolicyVersion, ')
          ..write('tosVersion: $tosVersion, ')
          ..write('consentUpdatedAt: $consentUpdatedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      key,
      themeMode,
      aiEnabled,
      aiSendPhotoConsent,
      aiWeatherEnabled,
      notificationsEnabled,
      onboardingCompleted,
      privacyPolicyVersion,
      tosVersion,
      consentUpdatedAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreferencesRecord &&
          other.key == this.key &&
          other.themeMode == this.themeMode &&
          other.aiEnabled == this.aiEnabled &&
          other.aiSendPhotoConsent == this.aiSendPhotoConsent &&
          other.aiWeatherEnabled == this.aiWeatherEnabled &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.privacyPolicyVersion == this.privacyPolicyVersion &&
          other.tosVersion == this.tosVersion &&
          other.consentUpdatedAt == this.consentUpdatedAt &&
          other.updatedAt == this.updatedAt);
}

class UserPreferencesCompanion extends UpdateCompanion<UserPreferencesRecord> {
  final Value<String> key;
  final Value<String> themeMode;
  final Value<bool> aiEnabled;
  final Value<bool> aiSendPhotoConsent;
  final Value<bool> aiWeatherEnabled;
  final Value<bool> notificationsEnabled;
  final Value<bool> onboardingCompleted;
  final Value<String> privacyPolicyVersion;
  final Value<String> tosVersion;
  final Value<DateTime> consentUpdatedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserPreferencesCompanion({
    this.key = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.aiEnabled = const Value.absent(),
    this.aiSendPhotoConsent = const Value.absent(),
    this.aiWeatherEnabled = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.privacyPolicyVersion = const Value.absent(),
    this.tosVersion = const Value.absent(),
    this.consentUpdatedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserPreferencesCompanion.insert({
    required String key,
    this.themeMode = const Value.absent(),
    this.aiEnabled = const Value.absent(),
    this.aiSendPhotoConsent = const Value.absent(),
    this.aiWeatherEnabled = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.privacyPolicyVersion = const Value.absent(),
    this.tosVersion = const Value.absent(),
    this.consentUpdatedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<UserPreferencesRecord> custom({
    Expression<String>? key,
    Expression<String>? themeMode,
    Expression<bool>? aiEnabled,
    Expression<bool>? aiSendPhotoConsent,
    Expression<bool>? aiWeatherEnabled,
    Expression<bool>? notificationsEnabled,
    Expression<bool>? onboardingCompleted,
    Expression<String>? privacyPolicyVersion,
    Expression<String>? tosVersion,
    Expression<DateTime>? consentUpdatedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (themeMode != null) 'theme_mode': themeMode,
      if (aiEnabled != null) 'ai_enabled': aiEnabled,
      if (aiSendPhotoConsent != null)
        'ai_send_photo_consent': aiSendPhotoConsent,
      if (aiWeatherEnabled != null) 'ai_weather_enabled': aiWeatherEnabled,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (privacyPolicyVersion != null)
        'privacy_policy_version': privacyPolicyVersion,
      if (tosVersion != null) 'tos_version': tosVersion,
      if (consentUpdatedAt != null) 'consent_updated_at': consentUpdatedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserPreferencesCompanion copyWith(
      {Value<String>? key,
      Value<String>? themeMode,
      Value<bool>? aiEnabled,
      Value<bool>? aiSendPhotoConsent,
      Value<bool>? aiWeatherEnabled,
      Value<bool>? notificationsEnabled,
      Value<bool>? onboardingCompleted,
      Value<String>? privacyPolicyVersion,
      Value<String>? tosVersion,
      Value<DateTime>? consentUpdatedAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return UserPreferencesCompanion(
      key: key ?? this.key,
      themeMode: themeMode ?? this.themeMode,
      aiEnabled: aiEnabled ?? this.aiEnabled,
      aiSendPhotoConsent: aiSendPhotoConsent ?? this.aiSendPhotoConsent,
      aiWeatherEnabled: aiWeatherEnabled ?? this.aiWeatherEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      privacyPolicyVersion: privacyPolicyVersion ?? this.privacyPolicyVersion,
      tosVersion: tosVersion ?? this.tosVersion,
      consentUpdatedAt: consentUpdatedAt ?? this.consentUpdatedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (aiEnabled.present) {
      map['ai_enabled'] = Variable<bool>(aiEnabled.value);
    }
    if (aiSendPhotoConsent.present) {
      map['ai_send_photo_consent'] = Variable<bool>(aiSendPhotoConsent.value);
    }
    if (aiWeatherEnabled.present) {
      map['ai_weather_enabled'] = Variable<bool>(aiWeatherEnabled.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (privacyPolicyVersion.present) {
      map['privacy_policy_version'] =
          Variable<String>(privacyPolicyVersion.value);
    }
    if (tosVersion.present) {
      map['tos_version'] = Variable<String>(tosVersion.value);
    }
    if (consentUpdatedAt.present) {
      map['consent_updated_at'] = Variable<DateTime>(consentUpdatedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('themeMode: $themeMode, ')
          ..write('aiEnabled: $aiEnabled, ')
          ..write('aiSendPhotoConsent: $aiSendPhotoConsent, ')
          ..write('aiWeatherEnabled: $aiWeatherEnabled, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('privacyPolicyVersion: $privacyPolicyVersion, ')
          ..write('tosVersion: $tosVersion, ')
          ..write('consentUpdatedAt: $consentUpdatedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataTable extends SyncMetadata
    with TableInfo<$SyncMetadataTable, SyncMetadataRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scopeKeyMeta =
      const VerificationMeta('scopeKey');
  @override
  late final GeneratedColumn<String> scopeKey = GeneratedColumn<String>(
      'scope_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastCursorMeta =
      const VerificationMeta('lastCursor');
  @override
  late final GeneratedColumn<String> lastCursor = GeneratedColumn<String>(
      'last_cursor', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('idle'));
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
      'last_synced_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [scopeKey, lastCursor, deviceId, status, lastSyncedAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(Insertable<SyncMetadataRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scope_key')) {
      context.handle(_scopeKeyMeta,
          scopeKey.isAcceptableOrUnknown(data['scope_key']!, _scopeKeyMeta));
    } else if (isInserting) {
      context.missing(_scopeKeyMeta);
    }
    if (data.containsKey('last_cursor')) {
      context.handle(
          _lastCursorMeta,
          lastCursor.isAcceptableOrUnknown(
              data['last_cursor']!, _lastCursorMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scopeKey};
  @override
  SyncMetadataRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataRecord(
      scopeKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scope_key'])!,
      lastCursor: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_cursor']),
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_synced_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SyncMetadataTable createAlias(String alias) {
    return $SyncMetadataTable(attachedDatabase, alias);
  }
}

class SyncMetadataRecord extends DataClass
    implements Insertable<SyncMetadataRecord> {
  final String scopeKey;
  final String? lastCursor;
  final String deviceId;
  final String status;
  final DateTime? lastSyncedAt;
  final DateTime updatedAt;
  const SyncMetadataRecord(
      {required this.scopeKey,
      this.lastCursor,
      required this.deviceId,
      required this.status,
      this.lastSyncedAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scope_key'] = Variable<String>(scopeKey);
    if (!nullToAbsent || lastCursor != null) {
      map['last_cursor'] = Variable<String>(lastCursor);
    }
    map['device_id'] = Variable<String>(deviceId);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SyncMetadataCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataCompanion(
      scopeKey: Value(scopeKey),
      lastCursor: lastCursor == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCursor),
      deviceId: Value(deviceId),
      status: Value(status),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SyncMetadataRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataRecord(
      scopeKey: serializer.fromJson<String>(json['scopeKey']),
      lastCursor: serializer.fromJson<String?>(json['lastCursor']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      status: serializer.fromJson<String>(json['status']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scopeKey': serializer.toJson<String>(scopeKey),
      'lastCursor': serializer.toJson<String?>(lastCursor),
      'deviceId': serializer.toJson<String>(deviceId),
      'status': serializer.toJson<String>(status),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SyncMetadataRecord copyWith(
          {String? scopeKey,
          Value<String?> lastCursor = const Value.absent(),
          String? deviceId,
          String? status,
          Value<DateTime?> lastSyncedAt = const Value.absent(),
          DateTime? updatedAt}) =>
      SyncMetadataRecord(
        scopeKey: scopeKey ?? this.scopeKey,
        lastCursor: lastCursor.present ? lastCursor.value : this.lastCursor,
        deviceId: deviceId ?? this.deviceId,
        status: status ?? this.status,
        lastSyncedAt:
            lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SyncMetadataRecord copyWithCompanion(SyncMetadataCompanion data) {
    return SyncMetadataRecord(
      scopeKey: data.scopeKey.present ? data.scopeKey.value : this.scopeKey,
      lastCursor:
          data.lastCursor.present ? data.lastCursor.value : this.lastCursor,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      status: data.status.present ? data.status.value : this.status,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataRecord(')
          ..write('scopeKey: $scopeKey, ')
          ..write('lastCursor: $lastCursor, ')
          ..write('deviceId: $deviceId, ')
          ..write('status: $status, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      scopeKey, lastCursor, deviceId, status, lastSyncedAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataRecord &&
          other.scopeKey == this.scopeKey &&
          other.lastCursor == this.lastCursor &&
          other.deviceId == this.deviceId &&
          other.status == this.status &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.updatedAt == this.updatedAt);
}

class SyncMetadataCompanion extends UpdateCompanion<SyncMetadataRecord> {
  final Value<String> scopeKey;
  final Value<String?> lastCursor;
  final Value<String> deviceId;
  final Value<String> status;
  final Value<DateTime?> lastSyncedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SyncMetadataCompanion({
    this.scopeKey = const Value.absent(),
    this.lastCursor = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.status = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataCompanion.insert({
    required String scopeKey,
    this.lastCursor = const Value.absent(),
    required String deviceId,
    this.status = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : scopeKey = Value(scopeKey),
        deviceId = Value(deviceId);
  static Insertable<SyncMetadataRecord> custom({
    Expression<String>? scopeKey,
    Expression<String>? lastCursor,
    Expression<String>? deviceId,
    Expression<String>? status,
    Expression<DateTime>? lastSyncedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scopeKey != null) 'scope_key': scopeKey,
      if (lastCursor != null) 'last_cursor': lastCursor,
      if (deviceId != null) 'device_id': deviceId,
      if (status != null) 'status': status,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataCompanion copyWith(
      {Value<String>? scopeKey,
      Value<String?>? lastCursor,
      Value<String>? deviceId,
      Value<String>? status,
      Value<DateTime?>? lastSyncedAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return SyncMetadataCompanion(
      scopeKey: scopeKey ?? this.scopeKey,
      lastCursor: lastCursor ?? this.lastCursor,
      deviceId: deviceId ?? this.deviceId,
      status: status ?? this.status,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scopeKey.present) {
      map['scope_key'] = Variable<String>(scopeKey.value);
    }
    if (lastCursor.present) {
      map['last_cursor'] = Variable<String>(lastCursor.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataCompanion(')
          ..write('scopeKey: $scopeKey, ')
          ..write('lastCursor: $lastCursor, ')
          ..write('deviceId: $deviceId, ')
          ..write('status: $status, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _idempotencyKeyMeta =
      const VerificationMeta('idempotencyKey');
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
      'idempotency_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _operationMeta =
      const VerificationMeta('operation');
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
      'operation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _baseVersionMeta =
      const VerificationMeta('baseVersion');
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
      'base_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _conflictJsonMeta =
      const VerificationMeta('conflictJson');
  @override
  late final GeneratedColumn<String> conflictJson = GeneratedColumn<String>(
      'conflict_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        idempotencyKey,
        entityType,
        entityId,
        operation,
        baseVersion,
        payloadJson,
        syncState,
        retryCount,
        lastError,
        conflictJson,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(Insertable<SyncOutboxRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
          _idempotencyKeyMeta,
          idempotencyKey.isAcceptableOrUnknown(
              data['idempotency_key']!, _idempotencyKeyMeta));
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(_operationMeta,
          operation.isAcceptableOrUnknown(data['operation']!, _operationMeta));
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(
          _baseVersionMeta,
          baseVersion.isAcceptableOrUnknown(
              data['base_version']!, _baseVersionMeta));
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('conflict_json')) {
      context.handle(
          _conflictJsonMeta,
          conflictJson.isAcceptableOrUnknown(
              data['conflict_json']!, _conflictJsonMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      idempotencyKey: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}idempotency_key'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      operation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation'])!,
      baseVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}base_version'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      conflictJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}conflict_json']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxRecord extends DataClass
    implements Insertable<SyncOutboxRecord> {
  final int id;
  final String idempotencyKey;
  final String entityType;
  final String entityId;
  final String operation;
  final int baseVersion;
  final String payloadJson;
  final String syncState;
  final int retryCount;
  final String? lastError;
  final String? conflictJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SyncOutboxRecord(
      {required this.id,
      required this.idempotencyKey,
      required this.entityType,
      required this.entityId,
      required this.operation,
      required this.baseVersion,
      required this.payloadJson,
      required this.syncState,
      required this.retryCount,
      this.lastError,
      this.conflictJson,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation'] = Variable<String>(operation);
    map['base_version'] = Variable<int>(baseVersion);
    map['payload_json'] = Variable<String>(payloadJson);
    map['sync_state'] = Variable<String>(syncState);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || conflictJson != null) {
      map['conflict_json'] = Variable<String>(conflictJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      baseVersion: Value(baseVersion),
      payloadJson: Value(payloadJson),
      syncState: Value(syncState),
      retryCount: Value(retryCount),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      conflictJson: conflictJson == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SyncOutboxRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxRecord(
      id: serializer.fromJson<int>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: serializer.fromJson<String>(json['operation']),
      baseVersion: serializer.fromJson<int>(json['baseVersion']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      syncState: serializer.fromJson<String>(json['syncState']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      conflictJson: serializer.fromJson<String?>(json['conflictJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(operation),
      'baseVersion': serializer.toJson<int>(baseVersion),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'syncState': serializer.toJson<String>(syncState),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastError': serializer.toJson<String?>(lastError),
      'conflictJson': serializer.toJson<String?>(conflictJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SyncOutboxRecord copyWith(
          {int? id,
          String? idempotencyKey,
          String? entityType,
          String? entityId,
          String? operation,
          int? baseVersion,
          String? payloadJson,
          String? syncState,
          int? retryCount,
          Value<String?> lastError = const Value.absent(),
          Value<String?> conflictJson = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      SyncOutboxRecord(
        id: id ?? this.id,
        idempotencyKey: idempotencyKey ?? this.idempotencyKey,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        operation: operation ?? this.operation,
        baseVersion: baseVersion ?? this.baseVersion,
        payloadJson: payloadJson ?? this.payloadJson,
        syncState: syncState ?? this.syncState,
        retryCount: retryCount ?? this.retryCount,
        lastError: lastError.present ? lastError.value : this.lastError,
        conflictJson:
            conflictJson.present ? conflictJson.value : this.conflictJson,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SyncOutboxRecord copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxRecord(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      baseVersion:
          data.baseVersion.present ? data.baseVersion.value : this.baseVersion,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      conflictJson: data.conflictJson.present
          ? data.conflictJson.value
          : this.conflictJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxRecord(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('syncState: $syncState, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('conflictJson: $conflictJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      idempotencyKey,
      entityType,
      entityId,
      operation,
      baseVersion,
      payloadJson,
      syncState,
      retryCount,
      lastError,
      conflictJson,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxRecord &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.baseVersion == this.baseVersion &&
          other.payloadJson == this.payloadJson &&
          other.syncState == this.syncState &&
          other.retryCount == this.retryCount &&
          other.lastError == this.lastError &&
          other.conflictJson == this.conflictJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxRecord> {
  final Value<int> id;
  final Value<String> idempotencyKey;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operation;
  final Value<int> baseVersion;
  final Value<String> payloadJson;
  final Value<String> syncState;
  final Value<int> retryCount;
  final Value<String?> lastError;
  final Value<String?> conflictJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.syncState = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.conflictJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    this.id = const Value.absent(),
    required String idempotencyKey,
    required String entityType,
    required String entityId,
    required String operation,
    this.baseVersion = const Value.absent(),
    required String payloadJson,
    this.syncState = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.conflictJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : idempotencyKey = Value(idempotencyKey),
        entityType = Value(entityType),
        entityId = Value(entityId),
        operation = Value(operation),
        payloadJson = Value(payloadJson);
  static Insertable<SyncOutboxRecord> custom({
    Expression<int>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<int>? baseVersion,
    Expression<String>? payloadJson,
    Expression<String>? syncState,
    Expression<int>? retryCount,
    Expression<String>? lastError,
    Expression<String>? conflictJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (baseVersion != null) 'base_version': baseVersion,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (syncState != null) 'sync_state': syncState,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastError != null) 'last_error': lastError,
      if (conflictJson != null) 'conflict_json': conflictJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SyncOutboxCompanion copyWith(
      {Value<int>? id,
      Value<String>? idempotencyKey,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? operation,
      Value<int>? baseVersion,
      Value<String>? payloadJson,
      Value<String>? syncState,
      Value<int>? retryCount,
      Value<String?>? lastError,
      Value<String?>? conflictJson,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      baseVersion: baseVersion ?? this.baseVersion,
      payloadJson: payloadJson ?? this.payloadJson,
      syncState: syncState ?? this.syncState,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      conflictJson: conflictJson ?? this.conflictJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (conflictJson.present) {
      map['conflict_json'] = Variable<String>(conflictJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('syncState: $syncState, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('conflictJson: $conflictJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $LocationsTable locations = $LocationsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $ColorsTableTable colorsTable = $ColorsTableTable(this);
  late final $ClothingItemsTable clothingItems = $ClothingItemsTable(this);
  late final $LocalMediaMetadataTable localMediaMetadata =
      $LocalMediaMetadataTable(this);
  late final $OutfitsTable outfits = $OutfitsTable(this);
  late final $OutfitItemsTable outfitItems = $OutfitItemsTable(this);
  late final $OutfitLogsTable outfitLogs = $OutfitLogsTable(this);
  late final $AiChatMessagesTable aiChatMessages = $AiChatMessagesTable(this);
  late final $AvatarProfilesTable avatarProfiles = $AvatarProfilesTable(this);
  late final $PackingListsTable packingLists = $PackingListsTable(this);
  late final $PackingItemsTable packingItems = $PackingItemsTable(this);
  late final $ClothingMovementsTable clothingMovements =
      $ClothingMovementsTable(this);
  late final $UserPreferencesTable userPreferences =
      $UserPreferencesTable(this);
  late final $SyncMetadataTable syncMetadata = $SyncMetadataTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        profiles,
        locations,
        categories,
        colorsTable,
        clothingItems,
        localMediaMetadata,
        outfits,
        outfitItems,
        outfitLogs,
        aiChatMessages,
        avatarProfiles,
        packingLists,
        packingItems,
        clothingMovements,
        userPreferences,
        syncMetadata,
        syncOutbox
      ];
}

typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  required String id,
  Value<String?> googleSubject,
  required String email,
  Value<String?> displayName,
  Value<String?> avatarUrl,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<String> id,
  Value<String?> googleSubject,
  Value<String> email,
  Value<String?> displayName,
  Value<String?> avatarUrl,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get googleSubject => $composableBuilder(
      column: $table.googleSubject, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get avatarUrl => $composableBuilder(
      column: $table.avatarUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get googleSubject => $composableBuilder(
      column: $table.googleSubject,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
      column: $table.avatarUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get googleSubject => $composableBuilder(
      column: $table.googleSubject, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => column);

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ProfilesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProfilesTable,
    ProfileRecord,
    $$ProfilesTableFilterComposer,
    $$ProfilesTableOrderingComposer,
    $$ProfilesTableAnnotationComposer,
    $$ProfilesTableCreateCompanionBuilder,
    $$ProfilesTableUpdateCompanionBuilder,
    (
      ProfileRecord,
      BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRecord>
    ),
    ProfileRecord,
    PrefetchHooks Function()> {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> googleSubject = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String?> displayName = const Value.absent(),
            Value<String?> avatarUrl = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProfilesCompanion(
            id: id,
            googleSubject: googleSubject,
            email: email,
            displayName: displayName,
            avatarUrl: avatarUrl,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> googleSubject = const Value.absent(),
            required String email,
            Value<String?> displayName = const Value.absent(),
            Value<String?> avatarUrl = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProfilesCompanion.insert(
            id: id,
            googleSubject: googleSubject,
            email: email,
            displayName: displayName,
            avatarUrl: avatarUrl,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ProfilesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProfilesTable,
    ProfileRecord,
    $$ProfilesTableFilterComposer,
    $$ProfilesTableOrderingComposer,
    $$ProfilesTableAnnotationComposer,
    $$ProfilesTableCreateCompanionBuilder,
    $$ProfilesTableUpdateCompanionBuilder,
    (
      ProfileRecord,
      BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRecord>
    ),
    ProfileRecord,
    PrefetchHooks Function()>;
typedef $$LocationsTableCreateCompanionBuilder = LocationsCompanion Function({
  required String id,
  required String name,
  Value<String?> description,
  Value<int> sortOrder,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocationsTableUpdateCompanionBuilder = LocationsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> description,
  Value<int> sortOrder,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$LocationsTableFilterComposer
    extends Composer<_$AppDatabase, $LocationsTable> {
  $$LocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$LocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocationsTable> {
  $$LocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocationsTable> {
  $$LocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocationsTable,
    LocationRecord,
    $$LocationsTableFilterComposer,
    $$LocationsTableOrderingComposer,
    $$LocationsTableAnnotationComposer,
    $$LocationsTableCreateCompanionBuilder,
    $$LocationsTableUpdateCompanionBuilder,
    (
      LocationRecord,
      BaseReferences<_$AppDatabase, $LocationsTable, LocationRecord>
    ),
    LocationRecord,
    PrefetchHooks Function()> {
  $$LocationsTableTableManager(_$AppDatabase db, $LocationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocationsCompanion(
            id: id,
            name: name,
            description: description,
            sortOrder: sortOrder,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> description = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocationsCompanion.insert(
            id: id,
            name: name,
            description: description,
            sortOrder: sortOrder,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocationsTable,
    LocationRecord,
    $$LocationsTableFilterComposer,
    $$LocationsTableOrderingComposer,
    $$LocationsTableAnnotationComposer,
    $$LocationsTableCreateCompanionBuilder,
    $$LocationsTableUpdateCompanionBuilder,
    (
      LocationRecord,
      BaseReferences<_$AppDatabase, $LocationsTable, LocationRecord>
    ),
    LocationRecord,
    PrefetchHooks Function()>;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String name,
  Value<String?> iconName,
  Value<int> sortOrder,
  Value<bool> isSystem,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> iconName,
  Value<int> sortOrder,
  Value<bool> isSystem,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconName => $composableBuilder(
      column: $table.iconName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSystem => $composableBuilder(
      column: $table.isSystem, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconName => $composableBuilder(
      column: $table.iconName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSystem => $composableBuilder(
      column: $table.isSystem, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get iconName =>
      $composableBuilder(column: $table.iconName, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CategoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CategoriesTable,
    CategoryRecord,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (
      CategoryRecord,
      BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRecord>
    ),
    CategoryRecord,
    PrefetchHooks Function()> {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> iconName = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<bool> isSystem = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriesCompanion(
            id: id,
            name: name,
            iconName: iconName,
            sortOrder: sortOrder,
            isSystem: isSystem,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> iconName = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<bool> isSystem = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriesCompanion.insert(
            id: id,
            name: name,
            iconName: iconName,
            sortOrder: sortOrder,
            isSystem: isSystem,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CategoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CategoriesTable,
    CategoryRecord,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (
      CategoryRecord,
      BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRecord>
    ),
    CategoryRecord,
    PrefetchHooks Function()>;
typedef $$ColorsTableTableCreateCompanionBuilder = ColorsTableCompanion
    Function({
  required String id,
  required String name,
  required String hexCode,
  Value<int> sortOrder,
  Value<bool> isSystem,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$ColorsTableTableUpdateCompanionBuilder = ColorsTableCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String> hexCode,
  Value<int> sortOrder,
  Value<bool> isSystem,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$ColorsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ColorsTableTable> {
  $$ColorsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hexCode => $composableBuilder(
      column: $table.hexCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSystem => $composableBuilder(
      column: $table.isSystem, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$ColorsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ColorsTableTable> {
  $$ColorsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hexCode => $composableBuilder(
      column: $table.hexCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSystem => $composableBuilder(
      column: $table.isSystem, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$ColorsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ColorsTableTable> {
  $$ColorsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get hexCode =>
      $composableBuilder(column: $table.hexCode, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ColorsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ColorsTableTable,
    ColorRecord,
    $$ColorsTableTableFilterComposer,
    $$ColorsTableTableOrderingComposer,
    $$ColorsTableTableAnnotationComposer,
    $$ColorsTableTableCreateCompanionBuilder,
    $$ColorsTableTableUpdateCompanionBuilder,
    (
      ColorRecord,
      BaseReferences<_$AppDatabase, $ColorsTableTable, ColorRecord>
    ),
    ColorRecord,
    PrefetchHooks Function()> {
  $$ColorsTableTableTableManager(_$AppDatabase db, $ColorsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ColorsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ColorsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ColorsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> hexCode = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<bool> isSystem = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ColorsTableCompanion(
            id: id,
            name: name,
            hexCode: hexCode,
            sortOrder: sortOrder,
            isSystem: isSystem,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String hexCode,
            Value<int> sortOrder = const Value.absent(),
            Value<bool> isSystem = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ColorsTableCompanion.insert(
            id: id,
            name: name,
            hexCode: hexCode,
            sortOrder: sortOrder,
            isSystem: isSystem,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ColorsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ColorsTableTable,
    ColorRecord,
    $$ColorsTableTableFilterComposer,
    $$ColorsTableTableOrderingComposer,
    $$ColorsTableTableAnnotationComposer,
    $$ColorsTableTableCreateCompanionBuilder,
    $$ColorsTableTableUpdateCompanionBuilder,
    (
      ColorRecord,
      BaseReferences<_$AppDatabase, $ColorsTableTable, ColorRecord>
    ),
    ColorRecord,
    PrefetchHooks Function()>;
typedef $$ClothingItemsTableCreateCompanionBuilder = ClothingItemsCompanion
    Function({
  required String id,
  required String name,
  Value<String?> brand,
  Value<String?> size,
  Value<String?> notes,
  Value<String?> categoryId,
  Value<String?> locationId,
  Value<String?> primaryColorId,
  Value<String?> primaryMediaId,
  Value<String> status,
  Value<DateTime?> purchaseDate,
  Value<bool> isFavorite,
  Value<int> wearCount,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$ClothingItemsTableUpdateCompanionBuilder = ClothingItemsCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String?> brand,
  Value<String?> size,
  Value<String?> notes,
  Value<String?> categoryId,
  Value<String?> locationId,
  Value<String?> primaryColorId,
  Value<String?> primaryMediaId,
  Value<String> status,
  Value<DateTime?> purchaseDate,
  Value<bool> isFavorite,
  Value<int> wearCount,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$ClothingItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ClothingItemsTable> {
  $$ClothingItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get brand => $composableBuilder(
      column: $table.brand, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get size => $composableBuilder(
      column: $table.size, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get locationId => $composableBuilder(
      column: $table.locationId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get primaryColorId => $composableBuilder(
      column: $table.primaryColorId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get primaryMediaId => $composableBuilder(
      column: $table.primaryMediaId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wearCount => $composableBuilder(
      column: $table.wearCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$ClothingItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClothingItemsTable> {
  $$ClothingItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get brand => $composableBuilder(
      column: $table.brand, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get size => $composableBuilder(
      column: $table.size, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get locationId => $composableBuilder(
      column: $table.locationId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get primaryColorId => $composableBuilder(
      column: $table.primaryColorId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get primaryMediaId => $composableBuilder(
      column: $table.primaryMediaId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wearCount => $composableBuilder(
      column: $table.wearCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$ClothingItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClothingItemsTable> {
  $$ClothingItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get locationId => $composableBuilder(
      column: $table.locationId, builder: (column) => column);

  GeneratedColumn<String> get primaryColorId => $composableBuilder(
      column: $table.primaryColorId, builder: (column) => column);

  GeneratedColumn<String> get primaryMediaId => $composableBuilder(
      column: $table.primaryMediaId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => column);

  GeneratedColumn<int> get wearCount =>
      $composableBuilder(column: $table.wearCount, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ClothingItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ClothingItemsTable,
    ClothingItemRecord,
    $$ClothingItemsTableFilterComposer,
    $$ClothingItemsTableOrderingComposer,
    $$ClothingItemsTableAnnotationComposer,
    $$ClothingItemsTableCreateCompanionBuilder,
    $$ClothingItemsTableUpdateCompanionBuilder,
    (
      ClothingItemRecord,
      BaseReferences<_$AppDatabase, $ClothingItemsTable, ClothingItemRecord>
    ),
    ClothingItemRecord,
    PrefetchHooks Function()> {
  $$ClothingItemsTableTableManager(_$AppDatabase db, $ClothingItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClothingItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClothingItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClothingItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> brand = const Value.absent(),
            Value<String?> size = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> categoryId = const Value.absent(),
            Value<String?> locationId = const Value.absent(),
            Value<String?> primaryColorId = const Value.absent(),
            Value<String?> primaryMediaId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> purchaseDate = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<int> wearCount = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ClothingItemsCompanion(
            id: id,
            name: name,
            brand: brand,
            size: size,
            notes: notes,
            categoryId: categoryId,
            locationId: locationId,
            primaryColorId: primaryColorId,
            primaryMediaId: primaryMediaId,
            status: status,
            purchaseDate: purchaseDate,
            isFavorite: isFavorite,
            wearCount: wearCount,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> brand = const Value.absent(),
            Value<String?> size = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> categoryId = const Value.absent(),
            Value<String?> locationId = const Value.absent(),
            Value<String?> primaryColorId = const Value.absent(),
            Value<String?> primaryMediaId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> purchaseDate = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<int> wearCount = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ClothingItemsCompanion.insert(
            id: id,
            name: name,
            brand: brand,
            size: size,
            notes: notes,
            categoryId: categoryId,
            locationId: locationId,
            primaryColorId: primaryColorId,
            primaryMediaId: primaryMediaId,
            status: status,
            purchaseDate: purchaseDate,
            isFavorite: isFavorite,
            wearCount: wearCount,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ClothingItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ClothingItemsTable,
    ClothingItemRecord,
    $$ClothingItemsTableFilterComposer,
    $$ClothingItemsTableOrderingComposer,
    $$ClothingItemsTableAnnotationComposer,
    $$ClothingItemsTableCreateCompanionBuilder,
    $$ClothingItemsTableUpdateCompanionBuilder,
    (
      ClothingItemRecord,
      BaseReferences<_$AppDatabase, $ClothingItemsTable, ClothingItemRecord>
    ),
    ClothingItemRecord,
    PrefetchHooks Function()>;
typedef $$LocalMediaMetadataTableCreateCompanionBuilder
    = LocalMediaMetadataCompanion Function({
  required String id,
  Value<String?> itemId,
  required String localPath,
  Value<String?> thumbnailPath,
  Value<String?> remoteObjectKey,
  required String mimeType,
  required int byteSize,
  Value<int?> width,
  Value<int?> height,
  required String checksumSha256,
  Value<String> uploadState,
  Value<int> sortOrder,
  Value<bool> isPrimary,
  Value<int> version,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalMediaMetadataTableUpdateCompanionBuilder
    = LocalMediaMetadataCompanion Function({
  Value<String> id,
  Value<String?> itemId,
  Value<String> localPath,
  Value<String?> thumbnailPath,
  Value<String?> remoteObjectKey,
  Value<String> mimeType,
  Value<int> byteSize,
  Value<int?> width,
  Value<int?> height,
  Value<String> checksumSha256,
  Value<String> uploadState,
  Value<int> sortOrder,
  Value<bool> isPrimary,
  Value<int> version,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$LocalMediaMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMediaMetadataTable> {
  $$LocalMediaMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemId => $composableBuilder(
      column: $table.itemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localPath => $composableBuilder(
      column: $table.localPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
      column: $table.thumbnailPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remoteObjectKey => $composableBuilder(
      column: $table.remoteObjectKey,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mimeType => $composableBuilder(
      column: $table.mimeType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get byteSize => $composableBuilder(
      column: $table.byteSize, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get width => $composableBuilder(
      column: $table.width, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get height => $composableBuilder(
      column: $table.height, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get checksumSha256 => $composableBuilder(
      column: $table.checksumSha256,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get uploadState => $composableBuilder(
      column: $table.uploadState, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPrimary => $composableBuilder(
      column: $table.isPrimary, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalMediaMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMediaMetadataTable> {
  $$LocalMediaMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemId => $composableBuilder(
      column: $table.itemId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localPath => $composableBuilder(
      column: $table.localPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
      column: $table.thumbnailPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remoteObjectKey => $composableBuilder(
      column: $table.remoteObjectKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mimeType => $composableBuilder(
      column: $table.mimeType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get byteSize => $composableBuilder(
      column: $table.byteSize, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get width => $composableBuilder(
      column: $table.width, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get height => $composableBuilder(
      column: $table.height, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get checksumSha256 => $composableBuilder(
      column: $table.checksumSha256,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get uploadState => $composableBuilder(
      column: $table.uploadState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
      column: $table.isPrimary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalMediaMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMediaMetadataTable> {
  $$LocalMediaMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
      column: $table.thumbnailPath, builder: (column) => column);

  GeneratedColumn<String> get remoteObjectKey => $composableBuilder(
      column: $table.remoteObjectKey, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<String> get checksumSha256 => $composableBuilder(
      column: $table.checksumSha256, builder: (column) => column);

  GeneratedColumn<String> get uploadState => $composableBuilder(
      column: $table.uploadState, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocalMediaMetadataTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalMediaMetadataTable,
    LocalMediaMetadataRecord,
    $$LocalMediaMetadataTableFilterComposer,
    $$LocalMediaMetadataTableOrderingComposer,
    $$LocalMediaMetadataTableAnnotationComposer,
    $$LocalMediaMetadataTableCreateCompanionBuilder,
    $$LocalMediaMetadataTableUpdateCompanionBuilder,
    (
      LocalMediaMetadataRecord,
      BaseReferences<_$AppDatabase, $LocalMediaMetadataTable,
          LocalMediaMetadataRecord>
    ),
    LocalMediaMetadataRecord,
    PrefetchHooks Function()> {
  $$LocalMediaMetadataTableTableManager(
      _$AppDatabase db, $LocalMediaMetadataTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMediaMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMediaMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMediaMetadataTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> itemId = const Value.absent(),
            Value<String> localPath = const Value.absent(),
            Value<String?> thumbnailPath = const Value.absent(),
            Value<String?> remoteObjectKey = const Value.absent(),
            Value<String> mimeType = const Value.absent(),
            Value<int> byteSize = const Value.absent(),
            Value<int?> width = const Value.absent(),
            Value<int?> height = const Value.absent(),
            Value<String> checksumSha256 = const Value.absent(),
            Value<String> uploadState = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<bool> isPrimary = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalMediaMetadataCompanion(
            id: id,
            itemId: itemId,
            localPath: localPath,
            thumbnailPath: thumbnailPath,
            remoteObjectKey: remoteObjectKey,
            mimeType: mimeType,
            byteSize: byteSize,
            width: width,
            height: height,
            checksumSha256: checksumSha256,
            uploadState: uploadState,
            sortOrder: sortOrder,
            isPrimary: isPrimary,
            version: version,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> itemId = const Value.absent(),
            required String localPath,
            Value<String?> thumbnailPath = const Value.absent(),
            Value<String?> remoteObjectKey = const Value.absent(),
            required String mimeType,
            required int byteSize,
            Value<int?> width = const Value.absent(),
            Value<int?> height = const Value.absent(),
            required String checksumSha256,
            Value<String> uploadState = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<bool> isPrimary = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalMediaMetadataCompanion.insert(
            id: id,
            itemId: itemId,
            localPath: localPath,
            thumbnailPath: thumbnailPath,
            remoteObjectKey: remoteObjectKey,
            mimeType: mimeType,
            byteSize: byteSize,
            width: width,
            height: height,
            checksumSha256: checksumSha256,
            uploadState: uploadState,
            sortOrder: sortOrder,
            isPrimary: isPrimary,
            version: version,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalMediaMetadataTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalMediaMetadataTable,
    LocalMediaMetadataRecord,
    $$LocalMediaMetadataTableFilterComposer,
    $$LocalMediaMetadataTableOrderingComposer,
    $$LocalMediaMetadataTableAnnotationComposer,
    $$LocalMediaMetadataTableCreateCompanionBuilder,
    $$LocalMediaMetadataTableUpdateCompanionBuilder,
    (
      LocalMediaMetadataRecord,
      BaseReferences<_$AppDatabase, $LocalMediaMetadataTable,
          LocalMediaMetadataRecord>
    ),
    LocalMediaMetadataRecord,
    PrefetchHooks Function()>;
typedef $$OutfitsTableCreateCompanionBuilder = OutfitsCompanion Function({
  required String id,
  required String name,
  Value<String?> notes,
  Value<String?> occasion,
  Value<String?> referenceMediaId,
  Value<bool> isFavorite,
  Value<int> wearCount,
  Value<DateTime?> lastWornAt,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$OutfitsTableUpdateCompanionBuilder = OutfitsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> notes,
  Value<String?> occasion,
  Value<String?> referenceMediaId,
  Value<bool> isFavorite,
  Value<int> wearCount,
  Value<DateTime?> lastWornAt,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$OutfitsTableFilterComposer
    extends Composer<_$AppDatabase, $OutfitsTable> {
  $$OutfitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get occasion => $composableBuilder(
      column: $table.occasion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get referenceMediaId => $composableBuilder(
      column: $table.referenceMediaId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wearCount => $composableBuilder(
      column: $table.wearCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastWornAt => $composableBuilder(
      column: $table.lastWornAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$OutfitsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutfitsTable> {
  $$OutfitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get occasion => $composableBuilder(
      column: $table.occasion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get referenceMediaId => $composableBuilder(
      column: $table.referenceMediaId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wearCount => $composableBuilder(
      column: $table.wearCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastWornAt => $composableBuilder(
      column: $table.lastWornAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$OutfitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutfitsTable> {
  $$OutfitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get occasion =>
      $composableBuilder(column: $table.occasion, builder: (column) => column);

  GeneratedColumn<String> get referenceMediaId => $composableBuilder(
      column: $table.referenceMediaId, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => column);

  GeneratedColumn<int> get wearCount =>
      $composableBuilder(column: $table.wearCount, builder: (column) => column);

  GeneratedColumn<DateTime> get lastWornAt => $composableBuilder(
      column: $table.lastWornAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$OutfitsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OutfitsTable,
    OutfitRecord,
    $$OutfitsTableFilterComposer,
    $$OutfitsTableOrderingComposer,
    $$OutfitsTableAnnotationComposer,
    $$OutfitsTableCreateCompanionBuilder,
    $$OutfitsTableUpdateCompanionBuilder,
    (OutfitRecord, BaseReferences<_$AppDatabase, $OutfitsTable, OutfitRecord>),
    OutfitRecord,
    PrefetchHooks Function()> {
  $$OutfitsTableTableManager(_$AppDatabase db, $OutfitsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> occasion = const Value.absent(),
            Value<String?> referenceMediaId = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<int> wearCount = const Value.absent(),
            Value<DateTime?> lastWornAt = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OutfitsCompanion(
            id: id,
            name: name,
            notes: notes,
            occasion: occasion,
            referenceMediaId: referenceMediaId,
            isFavorite: isFavorite,
            wearCount: wearCount,
            lastWornAt: lastWornAt,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> notes = const Value.absent(),
            Value<String?> occasion = const Value.absent(),
            Value<String?> referenceMediaId = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<int> wearCount = const Value.absent(),
            Value<DateTime?> lastWornAt = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OutfitsCompanion.insert(
            id: id,
            name: name,
            notes: notes,
            occasion: occasion,
            referenceMediaId: referenceMediaId,
            isFavorite: isFavorite,
            wearCount: wearCount,
            lastWornAt: lastWornAt,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OutfitsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $OutfitsTable,
    OutfitRecord,
    $$OutfitsTableFilterComposer,
    $$OutfitsTableOrderingComposer,
    $$OutfitsTableAnnotationComposer,
    $$OutfitsTableCreateCompanionBuilder,
    $$OutfitsTableUpdateCompanionBuilder,
    (OutfitRecord, BaseReferences<_$AppDatabase, $OutfitsTable, OutfitRecord>),
    OutfitRecord,
    PrefetchHooks Function()>;
typedef $$OutfitItemsTableCreateCompanionBuilder = OutfitItemsCompanion
    Function({
  required String id,
  required String outfitId,
  required String clothingItemId,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$OutfitItemsTableUpdateCompanionBuilder = OutfitItemsCompanion
    Function({
  Value<String> id,
  Value<String> outfitId,
  Value<String> clothingItemId,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$OutfitItemsTableFilterComposer
    extends Composer<_$AppDatabase, $OutfitItemsTable> {
  $$OutfitItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get outfitId => $composableBuilder(
      column: $table.outfitId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clothingItemId => $composableBuilder(
      column: $table.clothingItemId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$OutfitItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutfitItemsTable> {
  $$OutfitItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get outfitId => $composableBuilder(
      column: $table.outfitId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clothingItemId => $composableBuilder(
      column: $table.clothingItemId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$OutfitItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutfitItemsTable> {
  $$OutfitItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get outfitId =>
      $composableBuilder(column: $table.outfitId, builder: (column) => column);

  GeneratedColumn<String> get clothingItemId => $composableBuilder(
      column: $table.clothingItemId, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OutfitItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OutfitItemsTable,
    OutfitItemRecord,
    $$OutfitItemsTableFilterComposer,
    $$OutfitItemsTableOrderingComposer,
    $$OutfitItemsTableAnnotationComposer,
    $$OutfitItemsTableCreateCompanionBuilder,
    $$OutfitItemsTableUpdateCompanionBuilder,
    (
      OutfitItemRecord,
      BaseReferences<_$AppDatabase, $OutfitItemsTable, OutfitItemRecord>
    ),
    OutfitItemRecord,
    PrefetchHooks Function()> {
  $$OutfitItemsTableTableManager(_$AppDatabase db, $OutfitItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> outfitId = const Value.absent(),
            Value<String> clothingItemId = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OutfitItemsCompanion(
            id: id,
            outfitId: outfitId,
            clothingItemId: clothingItemId,
            sortOrder: sortOrder,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String outfitId,
            required String clothingItemId,
            Value<int> sortOrder = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OutfitItemsCompanion.insert(
            id: id,
            outfitId: outfitId,
            clothingItemId: clothingItemId,
            sortOrder: sortOrder,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OutfitItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $OutfitItemsTable,
    OutfitItemRecord,
    $$OutfitItemsTableFilterComposer,
    $$OutfitItemsTableOrderingComposer,
    $$OutfitItemsTableAnnotationComposer,
    $$OutfitItemsTableCreateCompanionBuilder,
    $$OutfitItemsTableUpdateCompanionBuilder,
    (
      OutfitItemRecord,
      BaseReferences<_$AppDatabase, $OutfitItemsTable, OutfitItemRecord>
    ),
    OutfitItemRecord,
    PrefetchHooks Function()>;
typedef $$OutfitLogsTableCreateCompanionBuilder = OutfitLogsCompanion Function({
  required String id,
  required String outfitId,
  required String wornDate,
  Value<String?> notes,
  Value<String?> weatherSummary,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$OutfitLogsTableUpdateCompanionBuilder = OutfitLogsCompanion Function({
  Value<String> id,
  Value<String> outfitId,
  Value<String> wornDate,
  Value<String?> notes,
  Value<String?> weatherSummary,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$OutfitLogsTableFilterComposer
    extends Composer<_$AppDatabase, $OutfitLogsTable> {
  $$OutfitLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get outfitId => $composableBuilder(
      column: $table.outfitId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get wornDate => $composableBuilder(
      column: $table.wornDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get weatherSummary => $composableBuilder(
      column: $table.weatherSummary,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$OutfitLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutfitLogsTable> {
  $$OutfitLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get outfitId => $composableBuilder(
      column: $table.outfitId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wornDate => $composableBuilder(
      column: $table.wornDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get weatherSummary => $composableBuilder(
      column: $table.weatherSummary,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$OutfitLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutfitLogsTable> {
  $$OutfitLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get outfitId =>
      $composableBuilder(column: $table.outfitId, builder: (column) => column);

  GeneratedColumn<String> get wornDate =>
      $composableBuilder(column: $table.wornDate, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get weatherSummary => $composableBuilder(
      column: $table.weatherSummary, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OutfitLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OutfitLogsTable,
    OutfitLogRecord,
    $$OutfitLogsTableFilterComposer,
    $$OutfitLogsTableOrderingComposer,
    $$OutfitLogsTableAnnotationComposer,
    $$OutfitLogsTableCreateCompanionBuilder,
    $$OutfitLogsTableUpdateCompanionBuilder,
    (
      OutfitLogRecord,
      BaseReferences<_$AppDatabase, $OutfitLogsTable, OutfitLogRecord>
    ),
    OutfitLogRecord,
    PrefetchHooks Function()> {
  $$OutfitLogsTableTableManager(_$AppDatabase db, $OutfitLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> outfitId = const Value.absent(),
            Value<String> wornDate = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> weatherSummary = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OutfitLogsCompanion(
            id: id,
            outfitId: outfitId,
            wornDate: wornDate,
            notes: notes,
            weatherSummary: weatherSummary,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String outfitId,
            required String wornDate,
            Value<String?> notes = const Value.absent(),
            Value<String?> weatherSummary = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OutfitLogsCompanion.insert(
            id: id,
            outfitId: outfitId,
            wornDate: wornDate,
            notes: notes,
            weatherSummary: weatherSummary,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OutfitLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $OutfitLogsTable,
    OutfitLogRecord,
    $$OutfitLogsTableFilterComposer,
    $$OutfitLogsTableOrderingComposer,
    $$OutfitLogsTableAnnotationComposer,
    $$OutfitLogsTableCreateCompanionBuilder,
    $$OutfitLogsTableUpdateCompanionBuilder,
    (
      OutfitLogRecord,
      BaseReferences<_$AppDatabase, $OutfitLogsTable, OutfitLogRecord>
    ),
    OutfitLogRecord,
    PrefetchHooks Function()>;
typedef $$AiChatMessagesTableCreateCompanionBuilder = AiChatMessagesCompanion
    Function({
  required String id,
  Value<String> sessionId,
  required String role,
  required String content,
  Value<String> recommendedItemIdsJson,
  Value<String> source,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$AiChatMessagesTableUpdateCompanionBuilder = AiChatMessagesCompanion
    Function({
  Value<String> id,
  Value<String> sessionId,
  Value<String> role,
  Value<String> content,
  Value<String> recommendedItemIdsJson,
  Value<String> source,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$AiChatMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $AiChatMessagesTable> {
  $$AiChatMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sessionId => $composableBuilder(
      column: $table.sessionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recommendedItemIdsJson => $composableBuilder(
      column: $table.recommendedItemIdsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$AiChatMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $AiChatMessagesTable> {
  $$AiChatMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sessionId => $composableBuilder(
      column: $table.sessionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recommendedItemIdsJson => $composableBuilder(
      column: $table.recommendedItemIdsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$AiChatMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiChatMessagesTable> {
  $$AiChatMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get recommendedItemIdsJson => $composableBuilder(
      column: $table.recommendedItemIdsJson, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AiChatMessagesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AiChatMessagesTable,
    AiChatMessageRecord,
    $$AiChatMessagesTableFilterComposer,
    $$AiChatMessagesTableOrderingComposer,
    $$AiChatMessagesTableAnnotationComposer,
    $$AiChatMessagesTableCreateCompanionBuilder,
    $$AiChatMessagesTableUpdateCompanionBuilder,
    (
      AiChatMessageRecord,
      BaseReferences<_$AppDatabase, $AiChatMessagesTable, AiChatMessageRecord>
    ),
    AiChatMessageRecord,
    PrefetchHooks Function()> {
  $$AiChatMessagesTableTableManager(
      _$AppDatabase db, $AiChatMessagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiChatMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiChatMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiChatMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> sessionId = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String> recommendedItemIdsJson = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AiChatMessagesCompanion(
            id: id,
            sessionId: sessionId,
            role: role,
            content: content,
            recommendedItemIdsJson: recommendedItemIdsJson,
            source: source,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String> sessionId = const Value.absent(),
            required String role,
            required String content,
            Value<String> recommendedItemIdsJson = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AiChatMessagesCompanion.insert(
            id: id,
            sessionId: sessionId,
            role: role,
            content: content,
            recommendedItemIdsJson: recommendedItemIdsJson,
            source: source,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AiChatMessagesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AiChatMessagesTable,
    AiChatMessageRecord,
    $$AiChatMessagesTableFilterComposer,
    $$AiChatMessagesTableOrderingComposer,
    $$AiChatMessagesTableAnnotationComposer,
    $$AiChatMessagesTableCreateCompanionBuilder,
    $$AiChatMessagesTableUpdateCompanionBuilder,
    (
      AiChatMessageRecord,
      BaseReferences<_$AppDatabase, $AiChatMessagesTable, AiChatMessageRecord>
    ),
    AiChatMessageRecord,
    PrefetchHooks Function()>;
typedef $$AvatarProfilesTableCreateCompanionBuilder = AvatarProfilesCompanion
    Function({
  required String id,
  Value<String> mode,
  Value<String> presetId,
  Value<String> modelAssetPath,
  Value<String> skinToneHex,
  Value<String> hairStyle,
  Value<String> hairColorHex,
  Value<int> heightCm,
  Value<int> weightKg,
  Value<String?> photoMediaId,
  Value<bool> photoConsentGranted,
  Value<DateTime?> photoConsentAt,
  Value<int> retentionDays,
  Value<bool> animationEnabled,
  Value<int> version,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$AvatarProfilesTableUpdateCompanionBuilder = AvatarProfilesCompanion
    Function({
  Value<String> id,
  Value<String> mode,
  Value<String> presetId,
  Value<String> modelAssetPath,
  Value<String> skinToneHex,
  Value<String> hairStyle,
  Value<String> hairColorHex,
  Value<int> heightCm,
  Value<int> weightKg,
  Value<String?> photoMediaId,
  Value<bool> photoConsentGranted,
  Value<DateTime?> photoConsentAt,
  Value<int> retentionDays,
  Value<bool> animationEnabled,
  Value<int> version,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$AvatarProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $AvatarProfilesTable> {
  $$AvatarProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mode => $composableBuilder(
      column: $table.mode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get presetId => $composableBuilder(
      column: $table.presetId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get modelAssetPath => $composableBuilder(
      column: $table.modelAssetPath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get skinToneHex => $composableBuilder(
      column: $table.skinToneHex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hairStyle => $composableBuilder(
      column: $table.hairStyle, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hairColorHex => $composableBuilder(
      column: $table.hairColorHex, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get heightCm => $composableBuilder(
      column: $table.heightCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get photoMediaId => $composableBuilder(
      column: $table.photoMediaId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get photoConsentGranted => $composableBuilder(
      column: $table.photoConsentGranted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get photoConsentAt => $composableBuilder(
      column: $table.photoConsentAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retentionDays => $composableBuilder(
      column: $table.retentionDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get animationEnabled => $composableBuilder(
      column: $table.animationEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$AvatarProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $AvatarProfilesTable> {
  $$AvatarProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mode => $composableBuilder(
      column: $table.mode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get presetId => $composableBuilder(
      column: $table.presetId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get modelAssetPath => $composableBuilder(
      column: $table.modelAssetPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get skinToneHex => $composableBuilder(
      column: $table.skinToneHex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hairStyle => $composableBuilder(
      column: $table.hairStyle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hairColorHex => $composableBuilder(
      column: $table.hairColorHex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get heightCm => $composableBuilder(
      column: $table.heightCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get photoMediaId => $composableBuilder(
      column: $table.photoMediaId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get photoConsentGranted => $composableBuilder(
      column: $table.photoConsentGranted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get photoConsentAt => $composableBuilder(
      column: $table.photoConsentAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retentionDays => $composableBuilder(
      column: $table.retentionDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get animationEnabled => $composableBuilder(
      column: $table.animationEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$AvatarProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AvatarProfilesTable> {
  $$AvatarProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get presetId =>
      $composableBuilder(column: $table.presetId, builder: (column) => column);

  GeneratedColumn<String> get modelAssetPath => $composableBuilder(
      column: $table.modelAssetPath, builder: (column) => column);

  GeneratedColumn<String> get skinToneHex => $composableBuilder(
      column: $table.skinToneHex, builder: (column) => column);

  GeneratedColumn<String> get hairStyle =>
      $composableBuilder(column: $table.hairStyle, builder: (column) => column);

  GeneratedColumn<String> get hairColorHex => $composableBuilder(
      column: $table.hairColorHex, builder: (column) => column);

  GeneratedColumn<int> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<int> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<String> get photoMediaId => $composableBuilder(
      column: $table.photoMediaId, builder: (column) => column);

  GeneratedColumn<bool> get photoConsentGranted => $composableBuilder(
      column: $table.photoConsentGranted, builder: (column) => column);

  GeneratedColumn<DateTime> get photoConsentAt => $composableBuilder(
      column: $table.photoConsentAt, builder: (column) => column);

  GeneratedColumn<int> get retentionDays => $composableBuilder(
      column: $table.retentionDays, builder: (column) => column);

  GeneratedColumn<bool> get animationEnabled => $composableBuilder(
      column: $table.animationEnabled, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$AvatarProfilesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AvatarProfilesTable,
    AvatarProfileRecord,
    $$AvatarProfilesTableFilterComposer,
    $$AvatarProfilesTableOrderingComposer,
    $$AvatarProfilesTableAnnotationComposer,
    $$AvatarProfilesTableCreateCompanionBuilder,
    $$AvatarProfilesTableUpdateCompanionBuilder,
    (
      AvatarProfileRecord,
      BaseReferences<_$AppDatabase, $AvatarProfilesTable, AvatarProfileRecord>
    ),
    AvatarProfileRecord,
    PrefetchHooks Function()> {
  $$AvatarProfilesTableTableManager(
      _$AppDatabase db, $AvatarProfilesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AvatarProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AvatarProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AvatarProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> mode = const Value.absent(),
            Value<String> presetId = const Value.absent(),
            Value<String> modelAssetPath = const Value.absent(),
            Value<String> skinToneHex = const Value.absent(),
            Value<String> hairStyle = const Value.absent(),
            Value<String> hairColorHex = const Value.absent(),
            Value<int> heightCm = const Value.absent(),
            Value<int> weightKg = const Value.absent(),
            Value<String?> photoMediaId = const Value.absent(),
            Value<bool> photoConsentGranted = const Value.absent(),
            Value<DateTime?> photoConsentAt = const Value.absent(),
            Value<int> retentionDays = const Value.absent(),
            Value<bool> animationEnabled = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AvatarProfilesCompanion(
            id: id,
            mode: mode,
            presetId: presetId,
            modelAssetPath: modelAssetPath,
            skinToneHex: skinToneHex,
            hairStyle: hairStyle,
            hairColorHex: hairColorHex,
            heightCm: heightCm,
            weightKg: weightKg,
            photoMediaId: photoMediaId,
            photoConsentGranted: photoConsentGranted,
            photoConsentAt: photoConsentAt,
            retentionDays: retentionDays,
            animationEnabled: animationEnabled,
            version: version,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String> mode = const Value.absent(),
            Value<String> presetId = const Value.absent(),
            Value<String> modelAssetPath = const Value.absent(),
            Value<String> skinToneHex = const Value.absent(),
            Value<String> hairStyle = const Value.absent(),
            Value<String> hairColorHex = const Value.absent(),
            Value<int> heightCm = const Value.absent(),
            Value<int> weightKg = const Value.absent(),
            Value<String?> photoMediaId = const Value.absent(),
            Value<bool> photoConsentGranted = const Value.absent(),
            Value<DateTime?> photoConsentAt = const Value.absent(),
            Value<int> retentionDays = const Value.absent(),
            Value<bool> animationEnabled = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AvatarProfilesCompanion.insert(
            id: id,
            mode: mode,
            presetId: presetId,
            modelAssetPath: modelAssetPath,
            skinToneHex: skinToneHex,
            hairStyle: hairStyle,
            hairColorHex: hairColorHex,
            heightCm: heightCm,
            weightKg: weightKg,
            photoMediaId: photoMediaId,
            photoConsentGranted: photoConsentGranted,
            photoConsentAt: photoConsentAt,
            retentionDays: retentionDays,
            animationEnabled: animationEnabled,
            version: version,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AvatarProfilesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AvatarProfilesTable,
    AvatarProfileRecord,
    $$AvatarProfilesTableFilterComposer,
    $$AvatarProfilesTableOrderingComposer,
    $$AvatarProfilesTableAnnotationComposer,
    $$AvatarProfilesTableCreateCompanionBuilder,
    $$AvatarProfilesTableUpdateCompanionBuilder,
    (
      AvatarProfileRecord,
      BaseReferences<_$AppDatabase, $AvatarProfilesTable, AvatarProfileRecord>
    ),
    AvatarProfileRecord,
    PrefetchHooks Function()>;
typedef $$PackingListsTableCreateCompanionBuilder = PackingListsCompanion
    Function({
  required String id,
  required String name,
  Value<String?> destination,
  Value<String?> originLocationId,
  Value<String?> destinationLocationId,
  Value<String?> startDate,
  Value<String?> endDate,
  Value<String> status,
  Value<String?> notes,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$PackingListsTableUpdateCompanionBuilder = PackingListsCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String?> destination,
  Value<String?> originLocationId,
  Value<String?> destinationLocationId,
  Value<String?> startDate,
  Value<String?> endDate,
  Value<String> status,
  Value<String?> notes,
  Value<int> version,
  Value<String> syncState,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$PackingListsTableFilterComposer
    extends Composer<_$AppDatabase, $PackingListsTable> {
  $$PackingListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get destination => $composableBuilder(
      column: $table.destination, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get originLocationId => $composableBuilder(
      column: $table.originLocationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get destinationLocationId => $composableBuilder(
      column: $table.destinationLocationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$PackingListsTableOrderingComposer
    extends Composer<_$AppDatabase, $PackingListsTable> {
  $$PackingListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get destination => $composableBuilder(
      column: $table.destination, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get originLocationId => $composableBuilder(
      column: $table.originLocationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get destinationLocationId => $composableBuilder(
      column: $table.destinationLocationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$PackingListsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PackingListsTable> {
  $$PackingListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get destination => $composableBuilder(
      column: $table.destination, builder: (column) => column);

  GeneratedColumn<String> get originLocationId => $composableBuilder(
      column: $table.originLocationId, builder: (column) => column);

  GeneratedColumn<String> get destinationLocationId => $composableBuilder(
      column: $table.destinationLocationId, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$PackingListsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PackingListsTable,
    PackingListRecord,
    $$PackingListsTableFilterComposer,
    $$PackingListsTableOrderingComposer,
    $$PackingListsTableAnnotationComposer,
    $$PackingListsTableCreateCompanionBuilder,
    $$PackingListsTableUpdateCompanionBuilder,
    (
      PackingListRecord,
      BaseReferences<_$AppDatabase, $PackingListsTable, PackingListRecord>
    ),
    PackingListRecord,
    PrefetchHooks Function()> {
  $$PackingListsTableTableManager(_$AppDatabase db, $PackingListsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PackingListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PackingListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PackingListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> destination = const Value.absent(),
            Value<String?> originLocationId = const Value.absent(),
            Value<String?> destinationLocationId = const Value.absent(),
            Value<String?> startDate = const Value.absent(),
            Value<String?> endDate = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PackingListsCompanion(
            id: id,
            name: name,
            destination: destination,
            originLocationId: originLocationId,
            destinationLocationId: destinationLocationId,
            startDate: startDate,
            endDate: endDate,
            status: status,
            notes: notes,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> destination = const Value.absent(),
            Value<String?> originLocationId = const Value.absent(),
            Value<String?> destinationLocationId = const Value.absent(),
            Value<String?> startDate = const Value.absent(),
            Value<String?> endDate = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PackingListsCompanion.insert(
            id: id,
            name: name,
            destination: destination,
            originLocationId: originLocationId,
            destinationLocationId: destinationLocationId,
            startDate: startDate,
            endDate: endDate,
            status: status,
            notes: notes,
            version: version,
            syncState: syncState,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PackingListsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PackingListsTable,
    PackingListRecord,
    $$PackingListsTableFilterComposer,
    $$PackingListsTableOrderingComposer,
    $$PackingListsTableAnnotationComposer,
    $$PackingListsTableCreateCompanionBuilder,
    $$PackingListsTableUpdateCompanionBuilder,
    (
      PackingListRecord,
      BaseReferences<_$AppDatabase, $PackingListsTable, PackingListRecord>
    ),
    PackingListRecord,
    PrefetchHooks Function()>;
typedef $$PackingItemsTableCreateCompanionBuilder = PackingItemsCompanion
    Function({
  required String id,
  required String packingListId,
  required String clothingItemId,
  Value<bool> isPacked,
  Value<DateTime?> packedAt,
  Value<String?> originalLocationId,
  Value<DateTime?> returnedAt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$PackingItemsTableUpdateCompanionBuilder = PackingItemsCompanion
    Function({
  Value<String> id,
  Value<String> packingListId,
  Value<String> clothingItemId,
  Value<bool> isPacked,
  Value<DateTime?> packedAt,
  Value<String?> originalLocationId,
  Value<DateTime?> returnedAt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$PackingItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PackingItemsTable> {
  $$PackingItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get packingListId => $composableBuilder(
      column: $table.packingListId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clothingItemId => $composableBuilder(
      column: $table.clothingItemId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPacked => $composableBuilder(
      column: $table.isPacked, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get packedAt => $composableBuilder(
      column: $table.packedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get originalLocationId => $composableBuilder(
      column: $table.originalLocationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get returnedAt => $composableBuilder(
      column: $table.returnedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$PackingItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PackingItemsTable> {
  $$PackingItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get packingListId => $composableBuilder(
      column: $table.packingListId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clothingItemId => $composableBuilder(
      column: $table.clothingItemId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPacked => $composableBuilder(
      column: $table.isPacked, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get packedAt => $composableBuilder(
      column: $table.packedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get originalLocationId => $composableBuilder(
      column: $table.originalLocationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get returnedAt => $composableBuilder(
      column: $table.returnedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$PackingItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PackingItemsTable> {
  $$PackingItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get packingListId => $composableBuilder(
      column: $table.packingListId, builder: (column) => column);

  GeneratedColumn<String> get clothingItemId => $composableBuilder(
      column: $table.clothingItemId, builder: (column) => column);

  GeneratedColumn<bool> get isPacked =>
      $composableBuilder(column: $table.isPacked, builder: (column) => column);

  GeneratedColumn<DateTime> get packedAt =>
      $composableBuilder(column: $table.packedAt, builder: (column) => column);

  GeneratedColumn<String> get originalLocationId => $composableBuilder(
      column: $table.originalLocationId, builder: (column) => column);

  GeneratedColumn<DateTime> get returnedAt => $composableBuilder(
      column: $table.returnedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PackingItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PackingItemsTable,
    PackingItemRecord,
    $$PackingItemsTableFilterComposer,
    $$PackingItemsTableOrderingComposer,
    $$PackingItemsTableAnnotationComposer,
    $$PackingItemsTableCreateCompanionBuilder,
    $$PackingItemsTableUpdateCompanionBuilder,
    (
      PackingItemRecord,
      BaseReferences<_$AppDatabase, $PackingItemsTable, PackingItemRecord>
    ),
    PackingItemRecord,
    PrefetchHooks Function()> {
  $$PackingItemsTableTableManager(_$AppDatabase db, $PackingItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PackingItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PackingItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PackingItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> packingListId = const Value.absent(),
            Value<String> clothingItemId = const Value.absent(),
            Value<bool> isPacked = const Value.absent(),
            Value<DateTime?> packedAt = const Value.absent(),
            Value<String?> originalLocationId = const Value.absent(),
            Value<DateTime?> returnedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PackingItemsCompanion(
            id: id,
            packingListId: packingListId,
            clothingItemId: clothingItemId,
            isPacked: isPacked,
            packedAt: packedAt,
            originalLocationId: originalLocationId,
            returnedAt: returnedAt,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String packingListId,
            required String clothingItemId,
            Value<bool> isPacked = const Value.absent(),
            Value<DateTime?> packedAt = const Value.absent(),
            Value<String?> originalLocationId = const Value.absent(),
            Value<DateTime?> returnedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PackingItemsCompanion.insert(
            id: id,
            packingListId: packingListId,
            clothingItemId: clothingItemId,
            isPacked: isPacked,
            packedAt: packedAt,
            originalLocationId: originalLocationId,
            returnedAt: returnedAt,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PackingItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PackingItemsTable,
    PackingItemRecord,
    $$PackingItemsTableFilterComposer,
    $$PackingItemsTableOrderingComposer,
    $$PackingItemsTableAnnotationComposer,
    $$PackingItemsTableCreateCompanionBuilder,
    $$PackingItemsTableUpdateCompanionBuilder,
    (
      PackingItemRecord,
      BaseReferences<_$AppDatabase, $PackingItemsTable, PackingItemRecord>
    ),
    PackingItemRecord,
    PrefetchHooks Function()>;
typedef $$ClothingMovementsTableCreateCompanionBuilder
    = ClothingMovementsCompanion Function({
  required String id,
  required String clothingItemId,
  Value<String?> fromLocationId,
  Value<String?> toLocationId,
  Value<String?> packingListId,
  Value<String?> reason,
  Value<DateTime> movedAt,
  Value<int> rowid,
});
typedef $$ClothingMovementsTableUpdateCompanionBuilder
    = ClothingMovementsCompanion Function({
  Value<String> id,
  Value<String> clothingItemId,
  Value<String?> fromLocationId,
  Value<String?> toLocationId,
  Value<String?> packingListId,
  Value<String?> reason,
  Value<DateTime> movedAt,
  Value<int> rowid,
});

class $$ClothingMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $ClothingMovementsTable> {
  $$ClothingMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clothingItemId => $composableBuilder(
      column: $table.clothingItemId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fromLocationId => $composableBuilder(
      column: $table.fromLocationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toLocationId => $composableBuilder(
      column: $table.toLocationId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get packingListId => $composableBuilder(
      column: $table.packingListId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get movedAt => $composableBuilder(
      column: $table.movedAt, builder: (column) => ColumnFilters(column));
}

class $$ClothingMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClothingMovementsTable> {
  $$ClothingMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clothingItemId => $composableBuilder(
      column: $table.clothingItemId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fromLocationId => $composableBuilder(
      column: $table.fromLocationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toLocationId => $composableBuilder(
      column: $table.toLocationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get packingListId => $composableBuilder(
      column: $table.packingListId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get movedAt => $composableBuilder(
      column: $table.movedAt, builder: (column) => ColumnOrderings(column));
}

class $$ClothingMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClothingMovementsTable> {
  $$ClothingMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clothingItemId => $composableBuilder(
      column: $table.clothingItemId, builder: (column) => column);

  GeneratedColumn<String> get fromLocationId => $composableBuilder(
      column: $table.fromLocationId, builder: (column) => column);

  GeneratedColumn<String> get toLocationId => $composableBuilder(
      column: $table.toLocationId, builder: (column) => column);

  GeneratedColumn<String> get packingListId => $composableBuilder(
      column: $table.packingListId, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get movedAt =>
      $composableBuilder(column: $table.movedAt, builder: (column) => column);
}

class $$ClothingMovementsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ClothingMovementsTable,
    ClothingMovementRecord,
    $$ClothingMovementsTableFilterComposer,
    $$ClothingMovementsTableOrderingComposer,
    $$ClothingMovementsTableAnnotationComposer,
    $$ClothingMovementsTableCreateCompanionBuilder,
    $$ClothingMovementsTableUpdateCompanionBuilder,
    (
      ClothingMovementRecord,
      BaseReferences<_$AppDatabase, $ClothingMovementsTable,
          ClothingMovementRecord>
    ),
    ClothingMovementRecord,
    PrefetchHooks Function()> {
  $$ClothingMovementsTableTableManager(
      _$AppDatabase db, $ClothingMovementsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClothingMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClothingMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClothingMovementsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> clothingItemId = const Value.absent(),
            Value<String?> fromLocationId = const Value.absent(),
            Value<String?> toLocationId = const Value.absent(),
            Value<String?> packingListId = const Value.absent(),
            Value<String?> reason = const Value.absent(),
            Value<DateTime> movedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ClothingMovementsCompanion(
            id: id,
            clothingItemId: clothingItemId,
            fromLocationId: fromLocationId,
            toLocationId: toLocationId,
            packingListId: packingListId,
            reason: reason,
            movedAt: movedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String clothingItemId,
            Value<String?> fromLocationId = const Value.absent(),
            Value<String?> toLocationId = const Value.absent(),
            Value<String?> packingListId = const Value.absent(),
            Value<String?> reason = const Value.absent(),
            Value<DateTime> movedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ClothingMovementsCompanion.insert(
            id: id,
            clothingItemId: clothingItemId,
            fromLocationId: fromLocationId,
            toLocationId: toLocationId,
            packingListId: packingListId,
            reason: reason,
            movedAt: movedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ClothingMovementsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ClothingMovementsTable,
    ClothingMovementRecord,
    $$ClothingMovementsTableFilterComposer,
    $$ClothingMovementsTableOrderingComposer,
    $$ClothingMovementsTableAnnotationComposer,
    $$ClothingMovementsTableCreateCompanionBuilder,
    $$ClothingMovementsTableUpdateCompanionBuilder,
    (
      ClothingMovementRecord,
      BaseReferences<_$AppDatabase, $ClothingMovementsTable,
          ClothingMovementRecord>
    ),
    ClothingMovementRecord,
    PrefetchHooks Function()>;
typedef $$UserPreferencesTableCreateCompanionBuilder = UserPreferencesCompanion
    Function({
  required String key,
  Value<String> themeMode,
  Value<bool> aiEnabled,
  Value<bool> aiSendPhotoConsent,
  Value<bool> aiWeatherEnabled,
  Value<bool> notificationsEnabled,
  Value<bool> onboardingCompleted,
  Value<String> privacyPolicyVersion,
  Value<String> tosVersion,
  Value<DateTime> consentUpdatedAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$UserPreferencesTableUpdateCompanionBuilder = UserPreferencesCompanion
    Function({
  Value<String> key,
  Value<String> themeMode,
  Value<bool> aiEnabled,
  Value<bool> aiSendPhotoConsent,
  Value<bool> aiWeatherEnabled,
  Value<bool> notificationsEnabled,
  Value<bool> onboardingCompleted,
  Value<String> privacyPolicyVersion,
  Value<String> tosVersion,
  Value<DateTime> consentUpdatedAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$UserPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get themeMode => $composableBuilder(
      column: $table.themeMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get aiEnabled => $composableBuilder(
      column: $table.aiEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get aiSendPhotoConsent => $composableBuilder(
      column: $table.aiSendPhotoConsent,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get aiWeatherEnabled => $composableBuilder(
      column: $table.aiWeatherEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
      column: $table.notificationsEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get privacyPolicyVersion => $composableBuilder(
      column: $table.privacyPolicyVersion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tosVersion => $composableBuilder(
      column: $table.tosVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get consentUpdatedAt => $composableBuilder(
      column: $table.consentUpdatedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$UserPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get themeMode => $composableBuilder(
      column: $table.themeMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get aiEnabled => $composableBuilder(
      column: $table.aiEnabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get aiSendPhotoConsent => $composableBuilder(
      column: $table.aiSendPhotoConsent,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get aiWeatherEnabled => $composableBuilder(
      column: $table.aiWeatherEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
      column: $table.notificationsEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get privacyPolicyVersion => $composableBuilder(
      column: $table.privacyPolicyVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tosVersion => $composableBuilder(
      column: $table.tosVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get consentUpdatedAt => $composableBuilder(
      column: $table.consentUpdatedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$UserPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<bool> get aiEnabled =>
      $composableBuilder(column: $table.aiEnabled, builder: (column) => column);

  GeneratedColumn<bool> get aiSendPhotoConsent => $composableBuilder(
      column: $table.aiSendPhotoConsent, builder: (column) => column);

  GeneratedColumn<bool> get aiWeatherEnabled => $composableBuilder(
      column: $table.aiWeatherEnabled, builder: (column) => column);

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
      column: $table.notificationsEnabled, builder: (column) => column);

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted, builder: (column) => column);

  GeneratedColumn<String> get privacyPolicyVersion => $composableBuilder(
      column: $table.privacyPolicyVersion, builder: (column) => column);

  GeneratedColumn<String> get tosVersion => $composableBuilder(
      column: $table.tosVersion, builder: (column) => column);

  GeneratedColumn<DateTime> get consentUpdatedAt => $composableBuilder(
      column: $table.consentUpdatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserPreferencesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserPreferencesTable,
    UserPreferencesRecord,
    $$UserPreferencesTableFilterComposer,
    $$UserPreferencesTableOrderingComposer,
    $$UserPreferencesTableAnnotationComposer,
    $$UserPreferencesTableCreateCompanionBuilder,
    $$UserPreferencesTableUpdateCompanionBuilder,
    (
      UserPreferencesRecord,
      BaseReferences<_$AppDatabase, $UserPreferencesTable,
          UserPreferencesRecord>
    ),
    UserPreferencesRecord,
    PrefetchHooks Function()> {
  $$UserPreferencesTableTableManager(
      _$AppDatabase db, $UserPreferencesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> themeMode = const Value.absent(),
            Value<bool> aiEnabled = const Value.absent(),
            Value<bool> aiSendPhotoConsent = const Value.absent(),
            Value<bool> aiWeatherEnabled = const Value.absent(),
            Value<bool> notificationsEnabled = const Value.absent(),
            Value<bool> onboardingCompleted = const Value.absent(),
            Value<String> privacyPolicyVersion = const Value.absent(),
            Value<String> tosVersion = const Value.absent(),
            Value<DateTime> consentUpdatedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserPreferencesCompanion(
            key: key,
            themeMode: themeMode,
            aiEnabled: aiEnabled,
            aiSendPhotoConsent: aiSendPhotoConsent,
            aiWeatherEnabled: aiWeatherEnabled,
            notificationsEnabled: notificationsEnabled,
            onboardingCompleted: onboardingCompleted,
            privacyPolicyVersion: privacyPolicyVersion,
            tosVersion: tosVersion,
            consentUpdatedAt: consentUpdatedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            Value<String> themeMode = const Value.absent(),
            Value<bool> aiEnabled = const Value.absent(),
            Value<bool> aiSendPhotoConsent = const Value.absent(),
            Value<bool> aiWeatherEnabled = const Value.absent(),
            Value<bool> notificationsEnabled = const Value.absent(),
            Value<bool> onboardingCompleted = const Value.absent(),
            Value<String> privacyPolicyVersion = const Value.absent(),
            Value<String> tosVersion = const Value.absent(),
            Value<DateTime> consentUpdatedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserPreferencesCompanion.insert(
            key: key,
            themeMode: themeMode,
            aiEnabled: aiEnabled,
            aiSendPhotoConsent: aiSendPhotoConsent,
            aiWeatherEnabled: aiWeatherEnabled,
            notificationsEnabled: notificationsEnabled,
            onboardingCompleted: onboardingCompleted,
            privacyPolicyVersion: privacyPolicyVersion,
            tosVersion: tosVersion,
            consentUpdatedAt: consentUpdatedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserPreferencesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserPreferencesTable,
    UserPreferencesRecord,
    $$UserPreferencesTableFilterComposer,
    $$UserPreferencesTableOrderingComposer,
    $$UserPreferencesTableAnnotationComposer,
    $$UserPreferencesTableCreateCompanionBuilder,
    $$UserPreferencesTableUpdateCompanionBuilder,
    (
      UserPreferencesRecord,
      BaseReferences<_$AppDatabase, $UserPreferencesTable,
          UserPreferencesRecord>
    ),
    UserPreferencesRecord,
    PrefetchHooks Function()>;
typedef $$SyncMetadataTableCreateCompanionBuilder = SyncMetadataCompanion
    Function({
  required String scopeKey,
  Value<String?> lastCursor,
  required String deviceId,
  Value<String> status,
  Value<DateTime?> lastSyncedAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$SyncMetadataTableUpdateCompanionBuilder = SyncMetadataCompanion
    Function({
  Value<String> scopeKey,
  Value<String?> lastCursor,
  Value<String> deviceId,
  Value<String> status,
  Value<DateTime?> lastSyncedAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SyncMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scopeKey => $composableBuilder(
      column: $table.scopeKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastCursor => $composableBuilder(
      column: $table.lastCursor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SyncMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scopeKey => $composableBuilder(
      column: $table.scopeKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastCursor => $composableBuilder(
      column: $table.lastCursor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scopeKey =>
      $composableBuilder(column: $table.scopeKey, builder: (column) => column);

  GeneratedColumn<String> get lastCursor => $composableBuilder(
      column: $table.lastCursor, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SyncMetadataTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncMetadataTable,
    SyncMetadataRecord,
    $$SyncMetadataTableFilterComposer,
    $$SyncMetadataTableOrderingComposer,
    $$SyncMetadataTableAnnotationComposer,
    $$SyncMetadataTableCreateCompanionBuilder,
    $$SyncMetadataTableUpdateCompanionBuilder,
    (
      SyncMetadataRecord,
      BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataRecord>
    ),
    SyncMetadataRecord,
    PrefetchHooks Function()> {
  $$SyncMetadataTableTableManager(_$AppDatabase db, $SyncMetadataTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> scopeKey = const Value.absent(),
            Value<String?> lastCursor = const Value.absent(),
            Value<String> deviceId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetadataCompanion(
            scopeKey: scopeKey,
            lastCursor: lastCursor,
            deviceId: deviceId,
            status: status,
            lastSyncedAt: lastSyncedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String scopeKey,
            Value<String?> lastCursor = const Value.absent(),
            required String deviceId,
            Value<String> status = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetadataCompanion.insert(
            scopeKey: scopeKey,
            lastCursor: lastCursor,
            deviceId: deviceId,
            status: status,
            lastSyncedAt: lastSyncedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncMetadataTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncMetadataTable,
    SyncMetadataRecord,
    $$SyncMetadataTableFilterComposer,
    $$SyncMetadataTableOrderingComposer,
    $$SyncMetadataTableAnnotationComposer,
    $$SyncMetadataTableCreateCompanionBuilder,
    $$SyncMetadataTableUpdateCompanionBuilder,
    (
      SyncMetadataRecord,
      BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataRecord>
    ),
    SyncMetadataRecord,
    PrefetchHooks Function()>;
typedef $$SyncOutboxTableCreateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  required String idempotencyKey,
  required String entityType,
  required String entityId,
  required String operation,
  Value<int> baseVersion,
  required String payloadJson,
  Value<String> syncState,
  Value<int> retryCount,
  Value<String?> lastError,
  Value<String?> conflictJson,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$SyncOutboxTableUpdateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  Value<String> idempotencyKey,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> operation,
  Value<int> baseVersion,
  Value<String> payloadJson,
  Value<String> syncState,
  Value<int> retryCount,
  Value<String?> lastError,
  Value<String?> conflictJson,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get baseVersion => $composableBuilder(
      column: $table.baseVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get conflictJson => $composableBuilder(
      column: $table.conflictJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get baseVersion => $composableBuilder(
      column: $table.baseVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get conflictJson => $composableBuilder(
      column: $table.conflictJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<int> get baseVersion => $composableBuilder(
      column: $table.baseVersion, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get conflictJson => $composableBuilder(
      column: $table.conflictJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SyncOutboxTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncOutboxTable,
    SyncOutboxRecord,
    $$SyncOutboxTableFilterComposer,
    $$SyncOutboxTableOrderingComposer,
    $$SyncOutboxTableAnnotationComposer,
    $$SyncOutboxTableCreateCompanionBuilder,
    $$SyncOutboxTableUpdateCompanionBuilder,
    (
      SyncOutboxRecord,
      BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxRecord>
    ),
    SyncOutboxRecord,
    PrefetchHooks Function()> {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> idempotencyKey = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<String> operation = const Value.absent(),
            Value<int> baseVersion = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String?> conflictJson = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SyncOutboxCompanion(
            id: id,
            idempotencyKey: idempotencyKey,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            baseVersion: baseVersion,
            payloadJson: payloadJson,
            syncState: syncState,
            retryCount: retryCount,
            lastError: lastError,
            conflictJson: conflictJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String idempotencyKey,
            required String entityType,
            required String entityId,
            required String operation,
            Value<int> baseVersion = const Value.absent(),
            required String payloadJson,
            Value<String> syncState = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String?> conflictJson = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SyncOutboxCompanion.insert(
            id: id,
            idempotencyKey: idempotencyKey,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            baseVersion: baseVersion,
            payloadJson: payloadJson,
            syncState: syncState,
            retryCount: retryCount,
            lastError: lastError,
            conflictJson: conflictJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncOutboxTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncOutboxTable,
    SyncOutboxRecord,
    $$SyncOutboxTableFilterComposer,
    $$SyncOutboxTableOrderingComposer,
    $$SyncOutboxTableAnnotationComposer,
    $$SyncOutboxTableCreateCompanionBuilder,
    $$SyncOutboxTableUpdateCompanionBuilder,
    (
      SyncOutboxRecord,
      BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxRecord>
    ),
    SyncOutboxRecord,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$LocationsTableTableManager get locations =>
      $$LocationsTableTableManager(_db, _db.locations);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$ColorsTableTableTableManager get colorsTable =>
      $$ColorsTableTableTableManager(_db, _db.colorsTable);
  $$ClothingItemsTableTableManager get clothingItems =>
      $$ClothingItemsTableTableManager(_db, _db.clothingItems);
  $$LocalMediaMetadataTableTableManager get localMediaMetadata =>
      $$LocalMediaMetadataTableTableManager(_db, _db.localMediaMetadata);
  $$OutfitsTableTableManager get outfits =>
      $$OutfitsTableTableManager(_db, _db.outfits);
  $$OutfitItemsTableTableManager get outfitItems =>
      $$OutfitItemsTableTableManager(_db, _db.outfitItems);
  $$OutfitLogsTableTableManager get outfitLogs =>
      $$OutfitLogsTableTableManager(_db, _db.outfitLogs);
  $$AiChatMessagesTableTableManager get aiChatMessages =>
      $$AiChatMessagesTableTableManager(_db, _db.aiChatMessages);
  $$AvatarProfilesTableTableManager get avatarProfiles =>
      $$AvatarProfilesTableTableManager(_db, _db.avatarProfiles);
  $$PackingListsTableTableManager get packingLists =>
      $$PackingListsTableTableManager(_db, _db.packingLists);
  $$PackingItemsTableTableManager get packingItems =>
      $$PackingItemsTableTableManager(_db, _db.packingItems);
  $$ClothingMovementsTableTableManager get clothingMovements =>
      $$ClothingMovementsTableTableManager(_db, _db.clothingMovements);
  $$UserPreferencesTableTableManager get userPreferences =>
      $$UserPreferencesTableTableManager(_db, _db.userPreferences);
  $$SyncMetadataTableTableManager get syncMetadata =>
      $$SyncMetadataTableTableManager(_db, _db.syncMetadata);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
}
