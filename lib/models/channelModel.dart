import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/enums/channelStatus.dart';
import '../core/enums/platformType.dart';

/// Firestore doc in `channels/{id}`:
/// { name, platform, url, status, createdAt }
class ChannelModel {
  final String id;
  final String name;
  final PlatformType platform;
  final String url;
  final ChannelStatus status;
  final DateTime? createdAt;
  final bool isLink;

  const ChannelModel({
    required this.id,
    required this.name,
    required this.platform,
    required this.url,
    required this.status,
    this.createdAt,
    this.isLink = false,
  });

  /// Returns null if the doc has an unknown/missing platform.
  static ChannelModel? tryFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) return null;
    final platform = PlatformType.fromName(data['platform'] as String?);
    if (platform == null) return null;

    return ChannelModel(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      platform: platform,
      url: (data['url'] as String?) ?? '',
      status: ChannelStatus.fromName(data['status'] as String?),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      isLink: data['isLink'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'platform': platform.name,
        'url': url,
        'isLink': isLink,        
        'status': status.name,
        'createdAt': createdAt != null
            ? Timestamp.fromDate(createdAt!)
            : FieldValue.serverTimestamp(),
      };
}