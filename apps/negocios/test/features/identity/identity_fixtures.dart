import 'dart:typed_data';

import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_slots.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';

/// The answer of `get_salon_identity` (fixture of the database, spec 009),
/// with a logo, a cover and a gallery added.
const Map<String, Object?> salonIdentityAnswer = {
  'logo': {
    'id': 'l1',
    'path': 'e/brand/l1.jpg',
    'small_path': 'e/brand/l1.sm.jpg',
  },
  'name': 'Studio Lírio',
  'cover': null,
  'photos': {
    'limits': {'gallery': 12, 'service': 1, 'portfolio': 30},
    'gallery': [
      {
        'id': 'g1',
        'path': 'e/gallery/g1.jpg',
        'small_path': 'e/gallery/g1.sm.jpg',
        'description': 'Bancada',
        'position': 1,
        'taken_down': null,
      },
      {
        'id': 'g2',
        'path': 'e/gallery/g2.jpg',
        'position': 2,
        'taken_down': {'at': '2026-11-30T15:00:00Z', 'reason': 'rosto'},
      },
      {'path': 'sem id'},
      'nope',
    ],
  },
  'status': 'approved',
  'tagline': 'Seu momento, sua cor',
  'can_edit': true,
  'initials': 'SL',
  'amenities': ['wifi', 'spa'],
  'description': null,
  'accent_color': '#b63b64',
  'goes_to_client': false,
  'payment_methods': ['pix', 'cash'],
  'instagram_handle': null,
  'suggested_initials': 'SL',
};

CatalogPhoto photo(String id, {String? takenDown, String? serviceId}) =>
    CatalogPhoto(
      id: id,
      path: 'e/gallery/$id.jpg',
      smallPath: 'e/gallery/$id.sm.jpg',
      description: 'Foto $id',
      serviceId: serviceId,
      takenDown: takenDown == null ? null : PhotoTakenDown(reason: takenDown),
    );

SalonIdentity identity({bool canEdit = true, CatalogPhoto? logo}) =>
    SalonIdentity(
      canEdit: canEdit,
      name: 'Studio Lírio',
      suggestedInitials: 'SL',
      logo: logo,
      saved: const IdentityDraft(
        accentColor: '#B63B64',
        tagline: 'Seu momento, sua cor',
        initials: 'SL',
        amenities: {Amenity.wifi},
        paymentMethods: {PaymentMethod.pix},
      ),
    );

SalonPhotos salonPhotos({bool canEdit = true, int gallery = 2}) => SalonPhotos(
  canEdit: canEdit,
  gallery: [
    for (var i = 1; i <= gallery; i++)
      photo('g$i', takenDown: i == 2 ? 'rosto de cliente' : null),
  ],
  services: [
    ServicePhotoSlot(serviceId: 's1', name: 'Escova', photo: photo('sp1')),
    const ServicePhotoSlot(serviceId: 's2', name: 'Corte'),
  ],
  team: [
    const StaffPhotoSlot(
      staffMemberId: 'st1',
      name: 'Ana',
      portfolioCount: 1,
      serviceIds: ['s1'],
      canEdit: true,
    ),
    const StaffPhotoSlot(staffMemberId: 'st2', name: 'Bia'),
  ],
);

final PickedPhoto pickedPhoto = PickedPhoto(
  name: 'sala.jpg',
  bytes: Uint8List.fromList([1, 2, 3]),
  mimeType: 'image/jpeg',
);

final PreparedPhoto preparedPhoto = PreparedPhoto(
  name: 'sala.jpg',
  sourceBytes: 3,
  large: Uint8List.fromList([1, 2]),
  width: 2048,
  height: 1536,
  small: Uint8List.fromList([1]),
);

const UploadedPhoto uploadedPhoto = UploadedPhoto(
  path: 'e/gallery/u.jpg',
  smallPath: 'e/gallery/u.sm.jpg',
  width: 2048,
  height: 1536,
  byteSize: 2,
);
