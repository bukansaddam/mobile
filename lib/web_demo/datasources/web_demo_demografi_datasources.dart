import 'package:akar/features/linmas/demografi/institusi/data/datasources/institusi_remote_datasource.dart';
import 'package:akar/features/linmas/demografi/institusi/data/models/institusi_category_model.dart';
import 'package:akar/features/linmas/demografi/institusi/data/models/institusi_model.dart';
import 'package:akar/features/linmas/demografi/organisasi/data/datasources/organisasi_remote_datasource.dart';
import 'package:akar/features/linmas/demografi/organisasi/data/models/organisasi_model.dart';
import 'package:akar/features/linmas/demografi/tokoh/data/datasources/tokoh_remote_datasource.dart';
import 'package:akar/features/linmas/demografi/tokoh/data/models/tokoh_model.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';

/// In-memory demo implementation of [TokohRemoteDatasource].
class WebDemoTokohRemoteDatasource implements TokohRemoteDatasource {
  WebDemoTokohRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 100),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  TokohModel _toModel(Map<String, dynamic> raw) {
    final normalized = Map<String, dynamic>.from(raw);
    normalized['professions'] ??= raw['role'] ?? 'Tokoh Masyarakat';
    normalized['affiliations'] ??= 'Sosial';
    normalized['ethnic'] ??= 'Sunda';
    return TokohModel.fromJson(normalized);
  }

  Map<String, dynamic> _toMap(TokohModel model, String id) {
    final now = DateTime.now();
    return model
        .copyWith(
          id: id,
          createdAt: model.createdAt ?? now,
          updatedAt: now,
        )
        .toJson();
  }

  @override
  Future<TokohResponseModel> getTokohList({
    int? page,
    int? perPage,
    String? label,
    String? field,
    String? name,
    String? affiliations,
    String? professions,
  }) async {
    await _delay();
    var items = _store.tokohList.map(_toModel).toList();

    final nameQuery = name?.trim().toLowerCase();
    if (nameQuery != null && nameQuery.isNotEmpty) {
      items = items
          .where((item) => item.nama.toLowerCase().contains(nameQuery))
          .toList();
    }

    final affFilter = (affiliations?.trim().isNotEmpty == true
            ? affiliations
            : label)
        ?.trim()
        .toLowerCase();
    if (affFilter != null && affFilter.isNotEmpty) {
      items = items
          .where((item) => item.afiliasi.toLowerCase() == affFilter)
          .toList();
    }

    final profFilter = (professions?.trim().isNotEmpty == true
            ? professions
            : field)
        ?.trim()
        .toLowerCase();
    if (profFilter != null && profFilter.isNotEmpty) {
      items = items
          .where((item) => item.profesi.toLowerCase() == profFilter)
          .toList();
    }

    final currentPage = page ?? 1;
    final limit = perPage ?? 10;
    final total = items.length;
    final lastPage = total == 0 ? 1 : (total / limit).ceil();
    final start = ((currentPage - 1) * limit).clamp(0, total);
    final end = (start + limit).clamp(0, total);

    return TokohResponseModel(
      success: true,
      data: items.sublist(start, end),
      meta: TokohMetaModel(
        currentPage: currentPage,
        lastPage: lastPage,
        perPage: limit,
        total: total,
      ),
    );
  }

  @override
  Future<TokohModel> addTokoh(TokohModel model) async {
    await _delay();
    final nextId = (_store.tokohList
                .map((e) => int.tryParse(e['id']?.toString() ?? '') ?? 0)
                .fold<int>(0, (max, val) => val > max ? val : max) +
            1)
        .toString();
    final map = _toMap(model, nextId);
    _store.tokohList.insert(0, map);
    AppLogger.i('[WEB_DEMO_TOKOH] Added tokoh $nextId');
    return _toModel(map);
  }

  @override
  Future<TokohModel> updateTokoh(String id, TokohModel model) async {
    await _delay();
    final idx = _store.tokohList.indexWhere(
      (item) => item['id']?.toString() == id,
    );
    final map = _toMap(model, id);
    if (idx >= 0) {
      _store.tokohList[idx] = map;
    } else {
      _store.tokohList.insert(0, map);
    }
    AppLogger.i('[WEB_DEMO_TOKOH] Updated tokoh $id');
    return _toModel(map);
  }

  @override
  Future<void> deleteTokoh(String id) async {
    await _delay();
    _store.tokohList.removeWhere((item) => item['id']?.toString() == id);
    AppLogger.i('[WEB_DEMO_TOKOH] Deleted tokoh $id');
  }
}

/// In-memory demo implementation of [OrganisasiRemoteDatasource].
class WebDemoOrganisasiRemoteDatasource implements OrganisasiRemoteDatasource {
  WebDemoOrganisasiRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 100),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  OrganisasiModel _toModel(Map<String, dynamic> raw) {
    final normalized = Map<String, dynamic>.from(raw);
    normalized['estimated_member_count'] ??= raw['member_count'] ?? 0;
    normalized['field'] ??= raw['category'] ?? 'Usaha';
    return OrganisasiModel.fromJson(normalized);
  }

  Map<String, dynamic> _toMap(OrganisasiModel model, String id) {
    final now = DateTime.now();
    final map = model
        .copyWith(
          id: id,
          createdAt: model.createdAt ?? now,
          updatedAt: now,
        )
        .toJson();
    if (model.province != null) map['province'] = model.province!.toJson();
    if (model.regency != null) map['regency'] = model.regency!.toJson();
    if (model.district != null) map['district'] = model.district!.toJson();
    if (model.village != null) map['village'] = model.village!.toJson();
    return map;
  }

  @override
  Future<OrganisasiResponseModel> getOrganisasiList({
    int? page,
    int? perPage,
    String? field,
    String? name,
  }) async {
    await _delay();
    var items = _store.organisasiList.map(_toModel).toList();

    final nameQuery = name?.trim().toLowerCase();
    if (nameQuery != null && nameQuery.isNotEmpty) {
      items = items
          .where((item) => item.nama.toLowerCase().contains(nameQuery))
          .toList();
    }

    final fieldFilter = field?.trim().toLowerCase();
    if (fieldFilter != null && fieldFilter.isNotEmpty) {
      items = items
          .where((item) => item.bidang.toLowerCase() == fieldFilter)
          .toList();
    }

    final currentPage = page ?? 1;
    final limit = perPage ?? 10;
    final total = items.length;
    final lastPage = total == 0 ? 1 : (total / limit).ceil();
    final start = ((currentPage - 1) * limit).clamp(0, total);
    final end = (start + limit).clamp(0, total);

    return OrganisasiResponseModel(
      success: true,
      data: items.sublist(start, end),
      meta: OrganisasiMetaModel(
        currentPage: currentPage,
        lastPage: lastPage,
        perPage: limit,
        total: total,
      ),
    );
  }

  @override
  Future<OrganisasiModel> addOrganisasi(OrganisasiModel model) async {
    await _delay();
    final nextId = (_store.organisasiList
                .map((e) => int.tryParse(e['id']?.toString() ?? '') ?? 0)
                .fold<int>(0, (max, val) => val > max ? val : max) +
            1)
        .toString();
    final map = _toMap(model, nextId);
    _store.organisasiList.insert(0, map);
    AppLogger.i('[WEB_DEMO_ORGANISASI] Added organisasi $nextId');
    return _toModel(map);
  }

  @override
  Future<OrganisasiModel> updateOrganisasi(
    String id,
    OrganisasiModel model,
  ) async {
    await _delay();
    final idx = _store.organisasiList.indexWhere(
      (item) => item['id']?.toString() == id,
    );
    final map = _toMap(model, id);
    if (idx >= 0) {
      _store.organisasiList[idx] = map;
    } else {
      _store.organisasiList.insert(0, map);
    }
    AppLogger.i('[WEB_DEMO_ORGANISASI] Updated organisasi $id');
    return _toModel(map);
  }

  @override
  Future<void> deleteOrganisasi(String id) async {
    await _delay();
    _store.organisasiList.removeWhere((item) => item['id']?.toString() == id);
    AppLogger.i('[WEB_DEMO_ORGANISASI] Deleted organisasi $id');
  }
}

/// In-memory demo implementation of [InstitusiRemoteDatasource].
class WebDemoInstitusiRemoteDatasource implements InstitusiRemoteDatasource {
  WebDemoInstitusiRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 100),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  static const List<Map<String, Object>> _defaultCategoryDefs = [
    {'id': 1, 'label': 'Pendidikan & Akademik', 'code': 'pendidikan'},
    {'id': 2, 'label': 'Kesehatan Masyarakat', 'code': 'kesehatan'},
    {'id': 3, 'label': 'Pemerintahan & Birokrasi', 'code': 'pemerintahan'},
    {'id': 4, 'label': 'Keagamaan & Sosial', 'code': 'keagamaan'},
  ];

  String? _resolveCategoryLabel(int? categoryId) {
    if (categoryId == null) return null;
    for (final cat in _defaultCategoryDefs) {
      if (cat['id'] == categoryId) {
        return cat['label'] as String;
      }
    }
    return null;
  }

  InstitusiModel _toModel(Map<String, dynamic> raw) {
    final normalized = Map<String, dynamic>.from(raw);
    normalized['scope'] ??= 'Kelurahan';
    return InstitusiModel.fromJson(normalized);
  }

  Map<String, dynamic> _toMap(InstitusiModel model, String id) {
    final now = DateTime.now();
    final resolvedCategory =
        model.kategori ?? _resolveCategoryLabel(model.categoryId);
    final map = model
        .copyWith(
          id: id,
          kategori: resolvedCategory,
          createdAt: model.createdAt ?? now,
          updatedAt: now,
        )
        .toJson();
    if (resolvedCategory != null) {
      map['category'] = resolvedCategory;
    }
    if (model.province != null) map['province'] = model.province!.toJson();
    if (model.regency != null) map['regency'] = model.regency!.toJson();
    if (model.district != null) map['district'] = model.district!.toJson();
    if (model.village != null) map['village'] = model.village!.toJson();
    return map;
  }

  @override
  Future<InstitusiResponseModel> getInstitusiList({
    int? page,
    int? perPage,
    String? scope,
    String? name,
    String? label,
  }) async {
    await _delay();
    var items = _store.institusiList.map(_toModel).toList();

    final nameQuery = name?.trim().toLowerCase();
    if (nameQuery != null && nameQuery.isNotEmpty) {
      items = items
          .where((item) => item.nama.toLowerCase().contains(nameQuery))
          .toList();
    }

    final scopeFilter = scope?.trim().toLowerCase();
    if (scopeFilter != null && scopeFilter.isNotEmpty) {
      final normalizedScope =
          scopeFilter == 'kabupaten_kota' ? 'kabupaten/kota' : scopeFilter;
      items = items
          .where((item) => item.scope.toLowerCase() == normalizedScope)
          .toList();
    }

    final labelFilter = label?.trim().toLowerCase();
    if (labelFilter != null && labelFilter.isNotEmpty) {
      items = items
          .where((item) => (item.kategori ?? '').toLowerCase() == labelFilter)
          .toList();
    }

    final currentPage = page ?? 1;
    final limit = perPage ?? 10;
    final total = items.length;
    final lastPage = total == 0 ? 1 : (total / limit).ceil();
    final start = ((currentPage - 1) * limit).clamp(0, total);
    final end = (start + limit).clamp(0, total);

    return InstitusiResponseModel(
      success: true,
      data: items.sublist(start, end),
      meta: InstitusiMetaModel(
        currentPage: currentPage,
        lastPage: lastPage,
        perPage: limit,
        total: total,
      ),
    );
  }

  @override
  Future<InstitusiModel> addInstitusi(InstitusiModel model) async {
    await _delay();
    final nextId = (_store.institusiList
                .map((e) => int.tryParse(e['id']?.toString() ?? '') ?? 0)
                .fold<int>(0, (max, val) => val > max ? val : max) +
            1)
        .toString();
    final map = _toMap(model, nextId);
    _store.institusiList.insert(0, map);
    AppLogger.i('[WEB_DEMO_INSTITUSI] Added institusi $nextId');
    return _toModel(map);
  }

  @override
  Future<InstitusiModel> updateInstitusi(
    String id,
    InstitusiModel model,
  ) async {
    await _delay();
    final idx = _store.institusiList.indexWhere(
      (item) => item['id']?.toString() == id,
    );
    final map = _toMap(model, id);
    if (idx >= 0) {
      _store.institusiList[idx] = map;
    } else {
      _store.institusiList.insert(0, map);
    }
    AppLogger.i('[WEB_DEMO_INSTITUSI] Updated institusi $id');
    return _toModel(map);
  }

  @override
  Future<void> deleteInstitusi(String id) async {
    await _delay();
    _store.institusiList.removeWhere((item) => item['id']?.toString() == id);
    AppLogger.i('[WEB_DEMO_INSTITUSI] Deleted institusi $id');
  }

  @override
  Future<List<InstitusiCategoryModel>> getCategories({
    String domain = 'institution',
  }) async {
    await _delay();
    return _defaultCategoryDefs
        .map(
          (cat) => InstitusiCategoryModel(
            id: cat['id'] as int,
            label: cat['label'] as String,
            code: cat['code'] as String,
            domain: domain,
          ),
        )
        .toList();
  }
}
