import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/session.dart';
import '../../core/widgets.dart';

typedef Message = ({String id, String title, String body, bool isRead, DateTime time});

final messagesProvider = FutureProvider.autoDispose<List<Message>>((ref) async {
  ref.watch(accountIdProvider);
  final rows = await ref
      .watch(apiClientProvider)
      .get<List<dynamic>>('/user/notifications', query: {'pageSize': 50});
  return [
    for (final row in rows.cast<Json>())
      (
        id: row['id'] as String,
        title: row['title'] as String,
        body: row['body'] as String,
        isRead: row['readAt'] != null,
        time: DateTime.parse(row['createdAt'] as String),
      ),
  ];
});

/// The latest 50 messages. Tap one to mark it as read.
class MessagesTab extends ConsumerWidget {
  const MessagesTab({super.key});

  Future<void> _markRead(BuildContext context, WidgetRef ref, Message message) async {
    try {
      await ref.read(apiClientProvider).post<Object?>('/user/notifications/${message.id}/read');
      ref.invalidate(messagesProvider);
    } on ApiException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncList<Message>(
    value: ref.watch(messagesProvider),
    onRefresh: () async => ref.invalidate(messagesProvider),
    emptyText: 'You have no messages.',
    itemBuilder: (context, message) => ListTile(
      title: Text(
        message.title,
        style: message.isRead ? null : const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text('${message.body}\n${formatDateTime(message.time)}'),
      onTap: message.isRead ? null : () => _markRead(context, ref, message),
    ),
  );
}
