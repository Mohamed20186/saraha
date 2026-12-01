import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/entities/upload_file.dart';
import '../../../../core/error/failures.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/domain/usecases/profile_usecases.dart';
import '../../domain/usecases/messages_usecases.dart';

enum SendStatus { loadingRecipient, ready, sending, sent, error }

class SendMessageState extends Equatable {
  const SendMessageState({
    this.status = SendStatus.loadingRecipient,
    this.recipient,
    this.failure,
  });

  final SendStatus status;
  final UserProfile? recipient;
  final Failure? failure;

  @override
  List<Object?> get props => [status, recipient, failure];
}

/// Public "send an anonymous message" screen. No login involved.
/// Uses a use case from ANOTHER feature (profile) to show who receives it:
/// features may depend on each other's domain layer, never on data/UI.
class SendMessageCubit extends Cubit<SendMessageState> {
  SendMessageCubit({
    required this.getPublicProfile,
    required this.sendUseCase,
  }) : super(const SendMessageState());

  final GetPublicProfileUseCase getPublicProfile;
  final SendMessageUseCase sendUseCase;

  Future<void> loadRecipient(String userId) async {
    emit(const SendMessageState());
    final result = await getPublicProfile(userId);
    result.fold(
      (f) => emit(SendMessageState(status: SendStatus.error, failure: f)),
      (user) =>
          emit(SendMessageState(status: SendStatus.ready, recipient: user)),
    );
  }

  Future<void> send({
    required String userId,
    String? content,
    List<UploadFile> attachments = const [],
  }) async {
    final recipient = state.recipient;
    emit(SendMessageState(status: SendStatus.sending, recipient: recipient));
    final result = await sendUseCase(
      SendMessageParams(
        userId: userId,
        content: content,
        attachments: attachments,
      ),
    );
    result.fold(
      (f) => emit(SendMessageState(
        status: SendStatus.error,
        recipient: recipient,
        failure: f,
      )),
      (_) => emit(SendMessageState(status: SendStatus.sent, recipient: recipient)),
    );
  }

  /// Back to the form after a successful send ("send another").
  void reset() => emit(
        SendMessageState(status: SendStatus.ready, recipient: state.recipient),
      );
}
