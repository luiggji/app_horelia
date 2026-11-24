/// The catalog of one salon as the sheet tells it, already in the values of
/// the database, with the sheet and row of each item for the errors.
library;

/// Where an item came from: the sheet and the row the owner sees.
class Source {
  /// Row [row] of [sheet].
  const Source(this.sheet, this.row);

  /// The name of the sheet.
  final String sheet;

  /// The row number, from 1.
  final int row;

  /// The `source` of the document of `admin_import_catalog`.
  Map<String, Object> toJson() => {'sheet': sheet, 'row': row};
}

/// A problem of the sheet or of the photos, with sheet, row and column
/// (CHK006). [code] is the same word the database uses when the rule is
/// the same (`price_required`, `invalid_duration`...).
class SheetIssue {
  /// A problem [code] at [sheet], [row] and [column], with a [hint] of
  /// what to do.
  const SheetIssue(this.sheet, this.row, this.column, this.code, [this.hint]);

  /// The sheet, or `null` for the whole file.
  final String? sheet;

  /// The row, or `null` for the whole sheet.
  final int? row;

  /// The column, or `null`.
  final String? column;

  /// The code of the problem.
  final String code;

  /// What to do about it, when the tool knows.
  final String? hint;

  /// "Serviços, linha 4, coluna preco: price_required".
  String describe() {
    final where = [
      ?sheet,
      if (row != null) 'linha $row',
      if (column != null) 'coluna $column',
    ];
    final text = hint == null ? code : '$code ($hint)';
    return where.isEmpty ? text : '${where.join(', ')}: $text';
  }

  @override
  String toString() => describe();

  /// [issues] in the order the owner reads the sheet: the whole file
  /// first, then by sheet (in the order of [sheetOrder]) and by row.
  static List<SheetIssue> sorted(
    Iterable<SheetIssue> issues,
    List<String> sheetOrder,
  ) {
    int rank(SheetIssue i) =>
        i.sheet == null ? -1 : sheetOrder.indexOf(i.sheet!);
    final indexed = issues.indexed.toList()
      ..sort((a, b) {
        final bySheet = rank(a.$2).compareTo(rank(b.$2));
        if (bySheet != 0) return bySheet;
        final byRow = (a.$2.row ?? 0).compareTo(b.$2.row ?? 0);
        return byRow != 0 ? byRow : a.$1.compareTo(b.$1);
      });
    return [for (final (_, issue) in indexed) issue];
  }
}

/// A photo the sheet cites by the name of its file in the photo folder.
class PhotoRef {
  /// The [file] with its [description] and whether the owner declared
  /// the authorization of who appears in it.
  const PhotoRef(this.file, {this.description, this.authorized = false});

  /// The file name in the photo folder.
  final String file;

  /// What the photo shows, for screen readers.
  final String? description;

  /// Whether the owner declared the authorization (FR-035).
  final bool authorized;
}

/// A time range of a day (`weekday` 1 to 7).
class HoursRow {
  /// From [startsAt] to [endsAt] (`HH:MM`) on [weekday].
  const HoursRow(this.source, this.weekday, this.startsAt, this.endsAt);

  /// Where it came from.
  final Source source;

  /// 1 (Monday) to 7 (Sunday).
  final int weekday;

  /// `HH:MM`.
  final String startsAt;

  /// `HH:MM`, up to `24:00`.
  final String endsAt;
}

/// A closure of the salon, inclusive dates (`yyyy-mm-dd`).
class ClosureRow {
  /// Closed from [startsOn] to [endsOn], with an internal [note].
  const ClosureRow(this.source, this.startsOn, this.endsOn, this.note);

  /// Where it came from.
  final Source source;

  /// The first closed day.
  final String startsOn;

  /// The last closed day.
  final String endsOn;

  /// Internal, the team only.
  final String? note;
}

/// A national holiday on which the salon opens.
class HolidayRow {
  /// The salon opens on [date] (`yyyy-mm-dd`).
  const HolidayRow(this.source, this.date);

  /// Where it came from.
  final Source source;

  /// The date of the holiday.
  final String date;
}

/// A variant or an add-on of a service.
class ItemRow {
  /// Item [key] of the service, [name], [durationMinutes], [priceCents].
  const ItemRow(
    this.source,
    this.key,
    this.name,
    this.durationMinutes,
    this.priceCents,
  );

  /// Where it came from.
  final Source source;

  /// Its code.
  final String key;

  /// Its name.
  final String name;

  /// Duration (of the variant, or added by the add-on).
  final int? durationMinutes;

  /// Price in cents (of the variant, or added by the add-on).
  final int? priceCents;
}

/// A service with its variants, add-ons and photo.
class ServiceSheet {
  /// A service of [key] in niche [nicheCode] and type [typeName].
  ServiceSheet(
    this.source,
    this.key, {
    required this.nicheCode,
    required this.typeName,
    required this.fields,
    this.photo,
  });

  /// Where it came from.
  final Source source;

  /// Its code.
  final String key;

  /// The code of its niche.
  final String nicheCode;

  /// The name of its service type.
  final String typeName;

  /// `name`, `description`, `price_mode`, `price_cents`... as the
  /// database reads them.
  final Map<String, Object?> fields;

  /// Its photo, if any.
  final PhotoRef? photo;

  /// Its variants, in order.
  final List<ItemRow> variants = [];

  /// Its add-ons, in order.
  final List<ItemRow> addons = [];
}

/// A professional of the team.
class StaffSheet {
  /// The record of [key] with [fields] and the services she does.
  StaffSheet(
    this.source,
    this.key, {
    required this.fields,
    required this.serviceKeys,
    this.photo,
    this.isOwner = false,
    this.email,
    this.role,
  });

  /// Where it came from.
  final Source source;

  /// Her code.
  final String key;

  /// `display_name`, `role_short`, `role_long`, `bio`, `active`.
  final Map<String, Object?> fields;

  /// The codes of the services she does.
  final List<String> serviceKeys;

  /// Her photo, if any.
  final PhotoRef? photo;

  /// Whether the record is the owner's own (P8).
  final bool isOwner;

  /// The e-mail for the invitation to the agenda (P8).
  final String? email;

  /// The role of that invitation (`professional` or `manager`).
  final String? role;

  /// Her week, when it is not the hours of the salon.
  final List<HoursRow> schedule = [];
}

/// A photo of the gallery or of a portfolio.
class PhotoSheet {
  /// The photo [key] of [kind] (`gallery` or `portfolio`).
  const PhotoSheet(
    this.source,
    this.key, {
    required this.kind,
    required this.photo,
    this.staffKey,
    this.serviceKey,
    this.title,
    this.tag,
  });

  /// Where it came from.
  final Source source;

  /// Its code.
  final String key;

  /// `gallery` or `portfolio`.
  final String kind;

  /// The file and its description.
  final PhotoRef photo;

  /// In the portfolio, the code of the professional.
  final String? staffKey;

  /// In the portfolio, the code of the service.
  final String? serviceKey;

  /// In the portfolio, the title.
  final String? title;

  /// In the portfolio, the tag.
  final String? tag;
}

/// The catalog of one salon.
class SalonSheet {
  /// The salon of the "Salão" row at [source], with its [establishment]
  /// fields as the database reads them.
  SalonSheet(
    this.source, {
    required this.establishment,
    required this.nicheOrder,
    this.logo,
    this.cover,
  });

  /// Where it came from.
  final Source source;

  /// `slug`, `owner_email`, `name`, `kind`, `plan_code`... as the
  /// document of `admin_import_catalog` names them.
  final Map<String, Object?> establishment;

  /// The niche codes in the salon's order (FR-011).
  final List<String> nicheOrder;

  /// The logo, if any.
  final PhotoRef? logo;

  /// The cover, if any.
  final PhotoRef? cover;

  /// The hours of the salon.
  final List<HoursRow> businessHours = [];

  /// The closures.
  final List<ClosureRow> closures = [];

  /// The holidays on which it opens.
  final List<HolidayRow> holidayOpenings = [];

  /// The services, in the order of the sheet.
  final List<ServiceSheet> services = [];

  /// The team, in the order of the sheet.
  final List<StaffSheet> staff = [];

  /// The gallery and the portfolios, in the order of the sheet.
  final List<PhotoSheet> photos = [];

  /// The web address that identifies the salon.
  String get slug => establishment['slug']! as String;

  /// Every photo file the salon cites.
  Iterable<String> get photoFiles => {
    ?logo?.file,
    ?cover?.file,
    for (final s in services) ?s.photo?.file,
    for (final m in staff) ?m.photo?.file,
    for (final p in photos) p.photo.file,
  };
}

/// What the reader got from a workbook: the salons and every problem.
class CatalogRead {
  /// The [salons] and the [issues].
  const CatalogRead(this.salons, this.issues);

  /// The salons, in the order of the "Salão" sheet.
  final List<SalonSheet> salons;

  /// Every problem found, empty when the sheet is fine.
  final List<SheetIssue> issues;
}
