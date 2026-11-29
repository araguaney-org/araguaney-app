import 'package:araguaney_app/core/api/generated/models/campaign_out.dart';
import 'package:araguaney_app/core/api/generated/models/center_out.dart';
import 'package:araguaney_app/core/db/app_database.dart';

/// A fixed moment, so the tests do not depend on the clock of whoever runs
/// them.
final testNow = DateTime.utc(2026, 8, 10, 12);

ProductTypeRow productTypeRow({
  String id = 'pt-1',
  String displayName = 'Paracetamol 500 mg',
  String category = 'MEDICINE',
  String? campaignId,
  String? gtin,
  bool isControlled = false,
}) => ProductTypeRow(
  id: id,
  displayName: displayName,
  category: category,
  gtin: gtin,
  isControlled: isControlled,
  campaignId: campaignId,
  createdAt: testNow,
);

BoxRow boxRow({
  String id = 'box-1',
  String code = 'CJ-0001',
  String centerId = 'center-1',
  String productTypeId = 'pt-1',
  int quantity = 10,
  String unit = 'unidad',

  /// Those of `BOX_STATUSES` in the backend: DRAFT, SEALED, SHIPPED, REJECTED.
  String status = 'DRAFT',
  DateTime? createdAt,
  DateTime? sealedAt,
}) => BoxRow(
  id: id,
  code: code,
  centerId: centerId,
  productTypeId: productTypeId,
  quantity: quantity,
  unit: unit,
  status: status,
  sealedAt: sealedAt,
  createdAt: createdAt ?? testNow,
);

Map<String, Object?> productTypeJson({
  String id = 'pt-1',
  String displayName = 'Paracetamol 500 mg',
  String category = 'MEDICINE',
  String? campaignId,
  String? gtin,
}) => {
  'id': id,
  'display_name': displayName,
  'category': category,
  'brand': null,
  'campaign_id': campaignId,
  'created_at': testNow.toIso8601String(),
  'default_unit': 'unidad',
  'form': null,
  'gtin': gtin,
  'inn_name': null,
  'is_controlled': false,
  'min_shelf_life_days': null,
  'strength': null,
  'unit_weight_kg': null,
  'unspsc_code': null,
};

Map<String, Object?> intakeJson({
  String id = 'intake-1',
  String campaignId = 'campaign-1',
  List<Map<String, Object?>>? boxes,
}) => {
  'id': id,
  'center_id': 'center-1',
  'campaign_id': campaignId,
  'donante_libre': null,
  'donor': null,
  'notes': null,
  'created_at': testNow.toIso8601String(),
  'boxes': boxes ?? [intakeBoxJson()],
};

/// The box as a capture returns it: with no `center_id` and no `pallet_id`,
/// which do not exist yet at that point.
Map<String, Object?> intakeBoxJson({
  String id = 'box-1',
  String code = 'BX-0001',
  String status = 'DRAFT',
}) => {
  'id': id,
  'code': code,
  'product_type_id': 'pt-1',
  'quantity': 10,
  'unit': 'unidad',
  'status': status,
  'batch': null,
  'created_at': testNow.toIso8601String(),
  'expiry_date': null,
  'reject_reason': null,
  'weight_kg': null,
};

Map<String, Object?> publicBoxJson({
  String code = 'BX-0001',
  String status = 'SEALED',
  String displayName = 'Paracetamol 500 mg',
}) => {
  'code': code,
  'status': status,
  'category': 'MEDICINE',
  'display_name': displayName,
  'quantity': 10,
  'unit': 'unidad',
  'expiry_date': null,
  'sealed_at': testNow.toIso8601String(),
  'delivered': false,
  'delivered_at': null,
};

Map<String, Object?> publicPalletJson({
  String code = 'TM-0001',
  String status = 'OPEN',
  String centerName = 'Centro Caracas',
}) => {
  'code': code,
  'status': status,
  'center_name': centerName,
  'box_count': 4,
  'closed_at': null,
  'delivered': false,
  'delivered_at': null,
};

Map<String, Object?> donationJson({
  String id = 'donation-1',
  String code = 'DN-0001',
  String status = 'REGISTERED',
  bool atypicalVolume = false,
  String? notes,
  List<Map<String, Object?>>? items,
  List<Map<String, Object?>>? photos,
  String? donorName,
}) => {
  'id': id,
  'code': code,
  'status': status,
  'donor_name': donorName,
  'created_at': testNow.toIso8601String(),
  'registered_at': testNow.toIso8601String(),
  'atypical_volume': atypicalVolume,
  'intended_campaign_id': null,
  'intended_center_id': null,
  'received_center_id': null,
  'notes': notes,
  'photos': photos ?? const [],
  'items': items ?? [donationItemJson(quantity: 3)],
};

Map<String, Object?> boxJson({
  String id = 'box-1',
  String code = 'CJ-0001',
  String productTypeId = 'pt-1',
  String status = 'DRAFT',
  int quantity = 10,
}) => {
  'id': id,
  'code': code,
  'center_id': 'center-1',
  'product_type_id': productTypeId,
  'quantity': quantity,
  'unit': 'unidad',
  'status': status,
  'batch': null,
  'created_at': testNow.toIso8601String(),
  'expiry_date': null,
  'intake_id': null,
  'pallet_id': null,
  'reject_reason': null,
  'sealed_at': null,
  'weight_kg': null,
};

Map<String, Object?> riskReviewJson({
  String id = 'rr-1',
  String? intakeId = 'intake-1',
  String kind = 'ATYPICAL_VOLUME',
  String? reason,

  /// The backend uses `PENDING`; the other states arrive from resolving.
  String status = 'PENDING',
}) => {
  'id': id,
  'center_id': 'center-1',
  'intake_id': intakeId,
  'kind': kind,
  'reason': reason,
  'status': status,
  'boxes': null,
  'review_note': null,
  'reviewed_at': null,
  'created_at': testNow.toIso8601String(),
};

Map<String, Object?> shipmentJson({
  String id = 'shipment-1',
  String reference = 'ENV-01',
  String destination = 'Caracas',
  String status = 'DELIVERED',
  List<Map<String, Object?>> pallets = const [],
  List<String> heightWarnings = const [],
}) => {
  'id': id,
  'reference': reference,
  'destination': destination,
  'status': status,
  'center_id': 'center-1',
  'campaign_id': null,
  'carrier': null,
  'closed_at': null,
  'created_at': testNow.toIso8601String(),
  'delivered_at': testNow.toIso8601String(),
  'height_profile': null,
  'height_warnings': heightWarnings,
  'notes': null,
  'pallets': pallets,
  'reconciled_at': null,
  'shipped_at': null,
};

Map<String, Object?> palletJson({
  String id = 'pallet-1',
  String code = 'TM-0001',
  String status = 'OPEN',
  String centerId = 'center-1',
  DateTime? closedAt,
}) => {
  'id': id,
  'code': code,
  'center_id': centerId,
  'shipment_id': null,
  'status': status,
  'notes': null,
  'tare_weight_kg': null,
  'gross_weight_kg': null,
  'height_cm': null,
  'closed_at': closedAt?.toIso8601String(),
  'created_at': testNow.toIso8601String(),
};

Map<String, Object?> palletDetailJson({
  String id = 'pallet-1',
  String code = 'TM-0001',
  String status = 'OPEN',
  List<Map<String, Object?>>? boxes,
}) => {
  ...palletJson(id: id, code: code, status: status),
  'boxes': boxes ?? [boxJson()],
  'boxes_weight_kg': null,
  'weight_discrepancy_kg': null,
};

Map<String, Object?> incidentJson({
  String id = 'incident-1',
  String type = 'DAMAGE',
  String description = 'Tarima mojada',
  String status = 'OPEN',
  DateTime? resolvedAt,
}) => {
  'id': id,
  'shipment_id': 'shipment-1',
  'pallet_id': null,
  'box_id': null,
  'type': type,
  'description': description,
  'status': status,
  'resolution_note': null,
  'resolved_at': resolvedAt?.toIso8601String(),
  'created_at': testNow.toIso8601String(),
};

Map<String, Object?> receptionJson({
  int received = 10,
  int totalBoxes = 10,
  String? consigneeName = 'Ana Pérez',
}) => {
  'id': 'reception-1',
  'shipment_id': 'shipment-1',
  'received_at': testNow.toIso8601String(),
  'consignee_name': consigneeName,
  'notes': null,
  'lines': const [],
  'pallet_weights': const [],
  'shrinkage': {
    'total_boxes': totalBoxes,
    'received': received,
    'not_received': totalBoxes - received,
    'shrinkage_pct': totalBoxes == 0
        ? 0
        : ((totalBoxes - received) / totalBoxes * 100).round(),
  },
};

Map<String, Object?> transferJson({
  String id = 'transfer-1',
  String status = 'REQUESTED',
  String fromCenterId = 'origin',
  String toCenterId = 'dest',
  String? fromCenterName,
  String? toCenterName,
  List<Map<String, Object?>>? boxes,
  List<Map<String, Object?>>? events,
}) => {
  'id': id,
  'from_center_id': fromCenterId,
  'to_center_id': toCenterId,
  'from_center_name': fromCenterName,
  'to_center_name': toCenterName,
  'status': status,
  'initiated_by': 'user-1',
  'notes': null,
  'created_at': testNow.toIso8601String(),
  'updated_at': testNow.toIso8601String(),
  'boxes': boxes ?? [boxJson()],
  'events': events ?? const [],
};

Map<String, Object?> threadJson({
  String id = 'thread-1',
  String title = 'Faltan cajas',
  String body = 'Nos quedamos sin cajas medianas',
  String threadType = 'PUBLIC',
}) => {
  'id': id,
  'title': title,
  'body': body,
  'sender_id': 'user-1',
  'campaign_id': 'campaign-1',
  'thread_type': threadType,
  'created_at': testNow.toIso8601String(),
  'updated_at': testNow.toIso8601String(),
};

Map<String, Object?> replyJson({
  String id = 'reply-1',
  String body = 'Salgo con veinte',
}) => {
  'id': id,
  'thread_id': 'thread-1',
  'sender_id': 'user-2',
  'body': body,
  'created_at': testNow.toIso8601String(),
  'attachments': const [],
};

Map<String, Object?> threadDetailJson({
  String body = 'Nos quedamos sin cajas medianas',
  List<Map<String, Object?>>? replies,
  List<Map<String, Object?>>? attachments,
}) => {
  ...threadJson(body: body),
  'replies': replies ?? const [],
  'attachments': attachments ?? const [],
  'participant_ids': const [],
};

Map<String, Object?> exportJobJson({
  String id = 'job-1',
  String kind = 'manifest',
  String status = 'PENDING',
  String? downloadUrl,
  String? error,
}) => {
  'id': id,
  'kind': kind,
  'status': status,
  'download_url': downloadUrl,
  'error': error,
};

Map<String, Object?> qrEventJson({
  String? fromStatus,
  String toStatus = 'SHIPPED',
  String? milestone,
  String? note,
  DateTime? ts,
  String? actorName,
}) => {
  'from_status': fromStatus,
  'to_status': toStatus,
  'milestone': milestone,
  'note': note,
  'ts': (ts ?? testNow).toIso8601String(),
  'actor_name': actorName,
};

CampaignOut campaign({
  String id = 'campaign-1',
  String name = 'Campaña de invierno',
  bool isGeneral = false,
}) => CampaignOut(
  id: id,
  name: name,
  slug: null,
  originCountry: null,
  destinationCountry: null,
  description: null,
  startDate: null,
  endDate: null,
  isActive: true,
  isGeneral: isGeneral,
  weightGoalKg: null,
  createdAt: testNow,
);

Map<String, Object?> userJson({
  String id = 'user-1',
  String email = 'ana@centro.test',
  String username = 'ana',
  String? fullName = 'Ana Pérez',
  String? centerRole = 'volunteer',
  String centerId = 'center-1',
  bool isActive = true,
}) => {
  'id': id,
  'email': email,
  'username': username,
  'full_name': fullName,
  'avatar_url': null,
  'role': 'user',
  'center_role': centerRole,
  'center_id': centerId,
  'country_code': null,
  'is_active': isActive,
  'totp_enabled': false,
  'must_accept_terms': false,
  'current_terms_version': '1.3',
};

Map<String, Object?> campaignMemberJson({
  String id = 'user-1',
  String email = 'ana@centro.test',
  String username = 'ana',
  String? fullName = 'Ana Pérez',
  String? centerRole = 'volunteer',
  String centerId = 'center-1',
  bool isActive = true,
}) => {
  'id': id,
  'email': email,
  'username': username,
  'full_name': fullName,
  'center_role': centerRole,
  'center_id': centerId,
  'is_active': isActive,
};

Map<String, Object?> donationItemJson({
  String id = 'item-1',
  String? freeText = 'Paracetamol 500 mg',
  String? productTypeId,
  int quantity = 10,
  String unit = 'caja',
  String addedBy = 'donor',
  String? receptionStatus,
}) => {
  'id': id,
  'product_type_id': productTypeId,
  'free_text': freeText,
  'quantity': quantity,
  'unit': unit,
  'added_by': addedBy,
  'reception_status': receptionStatus,
};

Map<String, Object?> donationPhotoJson({String id = 'photo-1'}) => {
  'id': id,
  'content_type': 'image/jpeg',
  'size_bytes': 1024,
  'created_at': testNow.toIso8601String(),
};

/// A centre from the contract, for screens that choose one.
CenterOut centerOut({
  required String id,
  required String name,
  bool isActive = true,
}) => CenterOut(
  id: id,
  name: name,
  isActive: isActive,
  address: null,
  contactEmail: null,
  contactName: null,
  contactPhone: null,
  countryCode: 'VE',
  createdAt: testNow,
  stateName: 'Miranda',
);
