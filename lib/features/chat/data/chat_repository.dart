import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/chat_model.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(firestore: FirebaseFirestore.instance);
});

class ChatRepository {
  final FirebaseFirestore firestore;

  ChatRepository({required this.firestore});

  Future<String> getOrCreateConversation({
    required String listingId,
    required String currentUserId,
    required String currentUserName,
    required String currentUserAvatar,
    required String peerId,
    required String peerName,
    required String peerAvatar,
  }) async {
    // Check if conversation already exists for this listing and participants
    final querySnapshot = await firestore
        .collection('conversations')
        .where('listingId', isEqualTo: listingId)
        .where('participantIds', arrayContains: currentUserId)
        .get();

    for (var doc in querySnapshot.docs) {
      final data = doc.data();
      final participants = List<String>.from(data['participantIds'] ?? []);
      if (participants.contains(peerId)) {
        return doc.id; // Existing conversation found
      }
    }

    // Create new conversation
    final docRef = firestore.collection('conversations').doc();
    final conversation = ConversationModel(
      id: docRef.id,
      listingId: listingId,
      participantIds: [currentUserId, peerId],
      participantNames: {
        currentUserId: currentUserName,
        peerId: peerName,
      },
      participantAvatars: {
        currentUserId: currentUserAvatar,
        peerId: peerAvatar,
      },
      lastMessage: 'Started conversation',
      lastMessageTime: DateTime.now(),
      unreadCount: {
        currentUserId: 0,
        peerId: 0,
      },
      createdAt: DateTime.now(),
    );

    await docRef.set(conversation.toMap());
    return docRef.id;
  }

  Stream<List<ConversationModel>> streamUserConversations(String userId) {
    return firestore
        .collection('conversations')
        .where('participantIds', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ConversationModel.fromMap(doc.data()))
            .toList());
  }

  Stream<List<MessageModel>> streamMessages(String conversationId) {
    return firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.data()))
            .toList());
  }

  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
    String? imageUrl,
  }) async {
    final messageRef = firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .doc();

    final message = MessageModel(
      id: messageRef.id,
      conversationId: conversationId,
      senderId: senderId,
      text: text,
      imageUrl: imageUrl,
      timestamp: DateTime.now(),
      isRead: false,
    );

    await firestore.runTransaction((transaction) async {
      transaction.set(messageRef, message.toMap());
      transaction.update(firestore.collection('conversations').doc(conversationId), {
        'lastMessage': text.isNotEmpty ? text : '[Image]',
        'lastMessageTime': Timestamp.fromDate(message.timestamp),
      });
    });
  }
}
