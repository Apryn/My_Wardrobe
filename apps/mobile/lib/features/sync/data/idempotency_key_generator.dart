import 'package:uuid/uuid.dart';
import '../domain/sync_models.dart';

class IdempotencyKeyGenerator {
  IdempotencyKeyGenerator({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  String generate({
    required SyncEntityType entityType,
    required String entityId,
    required SyncOperation operation,
  }) {
    final nonce = _uuid.v4().replaceAll('-', '').substring(0, 12);
    return '${entityType.wireName}:${operation.name}:$entityId:$nonce';
  }
}
