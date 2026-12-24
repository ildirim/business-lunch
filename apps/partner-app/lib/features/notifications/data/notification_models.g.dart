// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppNotification _$AppNotificationFromJson(Map<String, dynamic> json) => _AppNotification(
  id: json['id'] as String,
  template: json['template'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  readAt: json['readAt'] == null ? null : DateTime.parse(json['readAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$AppNotificationToJson(_AppNotification instance) => <String, dynamic>{
  'id': instance.id,
  'template': instance.template,
  'title': instance.title,
  'body': instance.body,
  'readAt': instance.readAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
};
