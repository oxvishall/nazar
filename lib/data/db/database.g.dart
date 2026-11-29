// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $PaymentsTable extends Payments
    with TableInfo<$PaymentsTable, PaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payeeMeta = const VerificationMeta('payee');
  @override
  late final GeneratedColumn<String> payee = GeneratedColumn<String>(
    'payee',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Category, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Category>($PaymentsTable.$convertercategory);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Direction, String> direction =
      GeneratedColumn<String>(
        'direction',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Direction>($PaymentsTable.$converterdirection);
  @override
  late final GeneratedColumnWithTypeConverter<TransactionSource, String>
  source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<TransactionSource>($PaymentsTable.$convertersource);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawSmsMeta = const VerificationMeta('rawSms');
  @override
  late final GeneratedColumn<String> rawSms = GeneratedColumn<String>(
    'raw_sms',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _needsReviewMeta = const VerificationMeta(
    'needsReview',
  );
  @override
  late final GeneratedColumn<bool> needsReview = GeneratedColumn<bool>(
    'needs_review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_review" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amountPaise,
    payee,
    category,
    date,
    direction,
    source,
    note,
    rawSms,
    reference,
    bank,
    needsReview,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('payee')) {
      context.handle(
        _payeeMeta,
        payee.isAcceptableOrUnknown(data['payee']!, _payeeMeta),
      );
    } else if (isInserting) {
      context.missing(_payeeMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('raw_sms')) {
      context.handle(
        _rawSmsMeta,
        rawSms.isAcceptableOrUnknown(data['raw_sms']!, _rawSmsMeta),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    }
    if (data.containsKey('needs_review')) {
      context.handle(
        _needsReviewMeta,
        needsReview.isAcceptableOrUnknown(
          data['needs_review']!,
          _needsReviewMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      payee: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payee'],
      )!,
      category: $PaymentsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      direction: $PaymentsTable.$converterdirection.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}direction'],
        )!,
      ),
      source: $PaymentsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      rawSms: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_sms'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      ),
      needsReview: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_review'],
      )!,
    );
  }

  @override
  $PaymentsTable createAlias(String alias) {
    return $PaymentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Category, String, String> $convertercategory =
      const EnumNameConverter<Category>(Category.values);
  static JsonTypeConverter2<Direction, String, String> $converterdirection =
      const EnumNameConverter<Direction>(Direction.values);
  static JsonTypeConverter2<TransactionSource, String, String>
  $convertersource = const EnumNameConverter<TransactionSource>(
    TransactionSource.values,
  );
}

class PaymentRow extends DataClass implements Insertable<PaymentRow> {
  /// Stable unique id (primary key).
  final String id;

  /// Amount in paise, always positive.
  final int amountPaise;

  /// Who was paid / who paid.
  final String payee;

  /// [Category] name.
  final Category category;

  /// When the payment happened.
  final DateTime date;

  /// [Direction] name (debit/credit).
  final Direction direction;

  /// [TransactionSource] name (sms/manual).
  final TransactionSource source;

  /// Optional user note.
  final String? note;

  /// Original SMS text (never leaves the phone).
  final String? rawSms;

  /// Bank/UPI reference, for spotting duplicates.
  final String? reference;

  /// Bank that sent the SMS (added in schema 2).
  final String? bank;

  /// Whether the app wants the user to confirm this payment.
  final bool needsReview;
  const PaymentRow({
    required this.id,
    required this.amountPaise,
    required this.payee,
    required this.category,
    required this.date,
    required this.direction,
    required this.source,
    this.note,
    this.rawSms,
    this.reference,
    this.bank,
    required this.needsReview,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['payee'] = Variable<String>(payee);
    {
      map['category'] = Variable<String>(
        $PaymentsTable.$convertercategory.toSql(category),
      );
    }
    map['date'] = Variable<DateTime>(date);
    {
      map['direction'] = Variable<String>(
        $PaymentsTable.$converterdirection.toSql(direction),
      );
    }
    {
      map['source'] = Variable<String>(
        $PaymentsTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || rawSms != null) {
      map['raw_sms'] = Variable<String>(rawSms);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || bank != null) {
      map['bank'] = Variable<String>(bank);
    }
    map['needs_review'] = Variable<bool>(needsReview);
    return map;
  }

  PaymentsCompanion toCompanion(bool nullToAbsent) {
    return PaymentsCompanion(
      id: Value(id),
      amountPaise: Value(amountPaise),
      payee: Value(payee),
      category: Value(category),
      date: Value(date),
      direction: Value(direction),
      source: Value(source),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      rawSms: rawSms == null && nullToAbsent
          ? const Value.absent()
          : Value(rawSms),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      bank: bank == null && nullToAbsent ? const Value.absent() : Value(bank),
      needsReview: Value(needsReview),
    );
  }

  factory PaymentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentRow(
      id: serializer.fromJson<String>(json['id']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      payee: serializer.fromJson<String>(json['payee']),
      category: $PaymentsTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      date: serializer.fromJson<DateTime>(json['date']),
      direction: $PaymentsTable.$converterdirection.fromJson(
        serializer.fromJson<String>(json['direction']),
      ),
      source: $PaymentsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      note: serializer.fromJson<String?>(json['note']),
      rawSms: serializer.fromJson<String?>(json['rawSms']),
      reference: serializer.fromJson<String?>(json['reference']),
      bank: serializer.fromJson<String?>(json['bank']),
      needsReview: serializer.fromJson<bool>(json['needsReview']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'payee': serializer.toJson<String>(payee),
      'category': serializer.toJson<String>(
        $PaymentsTable.$convertercategory.toJson(category),
      ),
      'date': serializer.toJson<DateTime>(date),
      'direction': serializer.toJson<String>(
        $PaymentsTable.$converterdirection.toJson(direction),
      ),
      'source': serializer.toJson<String>(
        $PaymentsTable.$convertersource.toJson(source),
      ),
      'note': serializer.toJson<String?>(note),
      'rawSms': serializer.toJson<String?>(rawSms),
      'reference': serializer.toJson<String?>(reference),
      'bank': serializer.toJson<String?>(bank),
      'needsReview': serializer.toJson<bool>(needsReview),
    };
  }

  PaymentRow copyWith({
    String? id,
    int? amountPaise,
    String? payee,
    Category? category,
    DateTime? date,
    Direction? direction,
    TransactionSource? source,
    Value<String?> note = const Value.absent(),
    Value<String?> rawSms = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    Value<String?> bank = const Value.absent(),
    bool? needsReview,
  }) => PaymentRow(
    id: id ?? this.id,
    amountPaise: amountPaise ?? this.amountPaise,
    payee: payee ?? this.payee,
    category: category ?? this.category,
    date: date ?? this.date,
    direction: direction ?? this.direction,
    source: source ?? this.source,
    note: note.present ? note.value : this.note,
    rawSms: rawSms.present ? rawSms.value : this.rawSms,
    reference: reference.present ? reference.value : this.reference,
    bank: bank.present ? bank.value : this.bank,
    needsReview: needsReview ?? this.needsReview,
  );
  PaymentRow copyWithCompanion(PaymentsCompanion data) {
    return PaymentRow(
      id: data.id.present ? data.id.value : this.id,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      payee: data.payee.present ? data.payee.value : this.payee,
      category: data.category.present ? data.category.value : this.category,
      date: data.date.present ? data.date.value : this.date,
      direction: data.direction.present ? data.direction.value : this.direction,
      source: data.source.present ? data.source.value : this.source,
      note: data.note.present ? data.note.value : this.note,
      rawSms: data.rawSms.present ? data.rawSms.value : this.rawSms,
      reference: data.reference.present ? data.reference.value : this.reference,
      bank: data.bank.present ? data.bank.value : this.bank,
      needsReview: data.needsReview.present
          ? data.needsReview.value
          : this.needsReview,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentRow(')
          ..write('id: $id, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('payee: $payee, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('direction: $direction, ')
          ..write('source: $source, ')
          ..write('note: $note, ')
          ..write('rawSms: $rawSms, ')
          ..write('reference: $reference, ')
          ..write('bank: $bank, ')
          ..write('needsReview: $needsReview')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amountPaise,
    payee,
    category,
    date,
    direction,
    source,
    note,
    rawSms,
    reference,
    bank,
    needsReview,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentRow &&
          other.id == this.id &&
          other.amountPaise == this.amountPaise &&
          other.payee == this.payee &&
          other.category == this.category &&
          other.date == this.date &&
          other.direction == this.direction &&
          other.source == this.source &&
          other.note == this.note &&
          other.rawSms == this.rawSms &&
          other.reference == this.reference &&
          other.bank == this.bank &&
          other.needsReview == this.needsReview);
}

class PaymentsCompanion extends UpdateCompanion<PaymentRow> {
  final Value<String> id;
  final Value<int> amountPaise;
  final Value<String> payee;
  final Value<Category> category;
  final Value<DateTime> date;
  final Value<Direction> direction;
  final Value<TransactionSource> source;
  final Value<String?> note;
  final Value<String?> rawSms;
  final Value<String?> reference;
  final Value<String?> bank;
  final Value<bool> needsReview;
  final Value<int> rowid;
  const PaymentsCompanion({
    this.id = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.payee = const Value.absent(),
    this.category = const Value.absent(),
    this.date = const Value.absent(),
    this.direction = const Value.absent(),
    this.source = const Value.absent(),
    this.note = const Value.absent(),
    this.rawSms = const Value.absent(),
    this.reference = const Value.absent(),
    this.bank = const Value.absent(),
    this.needsReview = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentsCompanion.insert({
    required String id,
    required int amountPaise,
    required String payee,
    required Category category,
    required DateTime date,
    required Direction direction,
    required TransactionSource source,
    this.note = const Value.absent(),
    this.rawSms = const Value.absent(),
    this.reference = const Value.absent(),
    this.bank = const Value.absent(),
    this.needsReview = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       amountPaise = Value(amountPaise),
       payee = Value(payee),
       category = Value(category),
       date = Value(date),
       direction = Value(direction),
       source = Value(source);
  static Insertable<PaymentRow> custom({
    Expression<String>? id,
    Expression<int>? amountPaise,
    Expression<String>? payee,
    Expression<String>? category,
    Expression<DateTime>? date,
    Expression<String>? direction,
    Expression<String>? source,
    Expression<String>? note,
    Expression<String>? rawSms,
    Expression<String>? reference,
    Expression<String>? bank,
    Expression<bool>? needsReview,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (payee != null) 'payee': payee,
      if (category != null) 'category': category,
      if (date != null) 'date': date,
      if (direction != null) 'direction': direction,
      if (source != null) 'source': source,
      if (note != null) 'note': note,
      if (rawSms != null) 'raw_sms': rawSms,
      if (reference != null) 'reference': reference,
      if (bank != null) 'bank': bank,
      if (needsReview != null) 'needs_review': needsReview,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentsCompanion copyWith({
    Value<String>? id,
    Value<int>? amountPaise,
    Value<String>? payee,
    Value<Category>? category,
    Value<DateTime>? date,
    Value<Direction>? direction,
    Value<TransactionSource>? source,
    Value<String?>? note,
    Value<String?>? rawSms,
    Value<String?>? reference,
    Value<String?>? bank,
    Value<bool>? needsReview,
    Value<int>? rowid,
  }) {
    return PaymentsCompanion(
      id: id ?? this.id,
      amountPaise: amountPaise ?? this.amountPaise,
      payee: payee ?? this.payee,
      category: category ?? this.category,
      date: date ?? this.date,
      direction: direction ?? this.direction,
      source: source ?? this.source,
      note: note ?? this.note,
      rawSms: rawSms ?? this.rawSms,
      reference: reference ?? this.reference,
      bank: bank ?? this.bank,
      needsReview: needsReview ?? this.needsReview,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (payee.present) {
      map['payee'] = Variable<String>(payee.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $PaymentsTable.$convertercategory.toSql(category.value),
      );
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(
        $PaymentsTable.$converterdirection.toSql(direction.value),
      );
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $PaymentsTable.$convertersource.toSql(source.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rawSms.present) {
      map['raw_sms'] = Variable<String>(rawSms.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (needsReview.present) {
      map['needs_review'] = Variable<bool>(needsReview.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsCompanion(')
          ..write('id: $id, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('payee: $payee, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('direction: $direction, ')
          ..write('source: $source, ')
          ..write('note: $note, ')
          ..write('rawSms: $rawSms, ')
          ..write('reference: $reference, ')
          ..write('bank: $bank, ')
          ..write('needsReview: $needsReview, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$NazarDatabase extends GeneratedDatabase {
  _$NazarDatabase(QueryExecutor e) : super(e);
  $NazarDatabaseManager get managers => $NazarDatabaseManager(this);
  late final $PaymentsTable payments = $PaymentsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [payments];
}

typedef $$PaymentsTableCreateCompanionBuilder =
    PaymentsCompanion Function({
      required String id,
      required int amountPaise,
      required String payee,
      required Category category,
      required DateTime date,
      required Direction direction,
      required TransactionSource source,
      Value<String?> note,
      Value<String?> rawSms,
      Value<String?> reference,
      Value<String?> bank,
      Value<bool> needsReview,
      Value<int> rowid,
    });
typedef $$PaymentsTableUpdateCompanionBuilder =
    PaymentsCompanion Function({
      Value<String> id,
      Value<int> amountPaise,
      Value<String> payee,
      Value<Category> category,
      Value<DateTime> date,
      Value<Direction> direction,
      Value<TransactionSource> source,
      Value<String?> note,
      Value<String?> rawSms,
      Value<String?> reference,
      Value<String?> bank,
      Value<bool> needsReview,
      Value<int> rowid,
    });

class $$PaymentsTableFilterComposer
    extends Composer<_$NazarDatabase, $PaymentsTable> {
  $$PaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payee => $composableBuilder(
    column: $table.payee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Category, Category, String> get category =>
      $composableBuilder(
        column: $table.category,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Direction, Direction, String> get direction =>
      $composableBuilder(
        column: $table.direction,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<TransactionSource, TransactionSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawSms => $composableBuilder(
    column: $table.rawSms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PaymentsTableOrderingComposer
    extends Composer<_$NazarDatabase, $PaymentsTable> {
  $$PaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payee => $composableBuilder(
    column: $table.payee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawSms => $composableBuilder(
    column: $table.rawSms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PaymentsTableAnnotationComposer
    extends Composer<_$NazarDatabase, $PaymentsTable> {
  $$PaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payee =>
      $composableBuilder(column: $table.payee, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Category, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Direction, String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransactionSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get rawSms =>
      $composableBuilder(column: $table.rawSms, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => column);

  GeneratedColumn<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => column,
  );
}

class $$PaymentsTableTableManager
    extends
        RootTableManager<
          _$NazarDatabase,
          $PaymentsTable,
          PaymentRow,
          $$PaymentsTableFilterComposer,
          $$PaymentsTableOrderingComposer,
          $$PaymentsTableAnnotationComposer,
          $$PaymentsTableCreateCompanionBuilder,
          $$PaymentsTableUpdateCompanionBuilder,
          (
            PaymentRow,
            BaseReferences<_$NazarDatabase, $PaymentsTable, PaymentRow>,
          ),
          PaymentRow,
          PrefetchHooks Function()
        > {
  $$PaymentsTableTableManager(_$NazarDatabase db, $PaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> payee = const Value.absent(),
                Value<Category> category = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<Direction> direction = const Value.absent(),
                Value<TransactionSource> source = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> rawSms = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> bank = const Value.absent(),
                Value<bool> needsReview = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentsCompanion(
                id: id,
                amountPaise: amountPaise,
                payee: payee,
                category: category,
                date: date,
                direction: direction,
                source: source,
                note: note,
                rawSms: rawSms,
                reference: reference,
                bank: bank,
                needsReview: needsReview,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int amountPaise,
                required String payee,
                required Category category,
                required DateTime date,
                required Direction direction,
                required TransactionSource source,
                Value<String?> note = const Value.absent(),
                Value<String?> rawSms = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> bank = const Value.absent(),
                Value<bool> needsReview = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentsCompanion.insert(
                id: id,
                amountPaise: amountPaise,
                payee: payee,
                category: category,
                date: date,
                direction: direction,
                source: source,
                note: note,
                rawSms: rawSms,
                reference: reference,
                bank: bank,
                needsReview: needsReview,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentsTable, PaymentRow>(table),
                  BaseReferences<_$NazarDatabase, $PaymentsTable, PaymentRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$NazarDatabase,
      $PaymentsTable,
      PaymentRow,
      $$PaymentsTableFilterComposer,
      $$PaymentsTableOrderingComposer,
      $$PaymentsTableAnnotationComposer,
      $$PaymentsTableCreateCompanionBuilder,
      $$PaymentsTableUpdateCompanionBuilder,
      (PaymentRow, BaseReferences<_$NazarDatabase, $PaymentsTable, PaymentRow>),
      PaymentRow,
      PrefetchHooks Function()
    >;

class $NazarDatabaseManager {
  final _$NazarDatabase _db;
  $NazarDatabaseManager(this._db);
  $$PaymentsTableTableManager get payments =>
      $$PaymentsTableTableManager(_db, _db.payments);
}
