import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/modules/personal/model/personal_detail_model.dart';

enum DevicePlatform { android, ios }

enum DeviceTab { home, projects, chat, profile }

typedef ChatMessage = ({bool fromKunal, String text});

class DevicePreviewState extends Equatable {
  const DevicePreviewState({
    this.platform = DevicePlatform.android,
    this.tab = DeviceTab.home,
    this.messages = const [],
    this.asked = const {},
    this.typing = false,
  });

  final DevicePlatform platform;
  final DeviceTab tab;

  /// The conversation after the intro line, oldest first.
  final List<ChatMessage> messages;

  /// Ids of the questions already asked; their chips are hidden.
  final Set<String> asked;
  final bool typing;

  bool get isAndroid => platform == DevicePlatform.android;

  DevicePreviewState copyWith({
    DevicePlatform? platform,
    DeviceTab? tab,
    List<ChatMessage>? messages,
    Set<String>? asked,
    bool? typing,
  }) =>
      DevicePreviewState(
        platform: platform ?? this.platform,
        tab: tab ?? this.tab,
        messages: messages ?? this.messages,
        asked: asked ?? this.asked,
        typing: typing ?? this.typing,
      );

  @override
  List<Object?> get props => [platform, tab, messages, asked, typing];
}

/// The hero's phone: which platform and tab it shows, and its scripted chat.
class DevicePreviewCubit extends Cubit<DevicePreviewState> {
  DevicePreviewCubit({this.replyDelay = const Duration(milliseconds: 850)})
      : super(const DevicePreviewState());

  /// How long "Kunal is typing" shows before an answer.
  final Duration replyDelay;
  Timer? _reply;

  void showPlatform(DevicePlatform platform) =>
      emit(state.copyWith(platform: platform));

  void showTab(DeviceTab tab) => emit(state.copyWith(tab: tab));

  /// Posts the question, then the answer after [replyDelay]. Ignored while an
  /// answer is pending.
  void ask(ChatReply question) {
    if (state.typing) return;
    emit(state.copyWith(
      messages: [...state.messages, (fromKunal: false, text: question.label)],
      asked: {...state.asked, question.id},
      typing: true,
    ));
    _reply = Timer(replyDelay, () {
      if (isClosed) return;
      emit(state.copyWith(
        messages: [...state.messages, (fromKunal: true, text: question.answer)],
        typing: false,
      ));
    });
  }

  void startOver() {
    _reply?.cancel();
    emit(state.copyWith(messages: const [], asked: const {}, typing: false));
  }

  @override
  Future<void> close() {
    _reply?.cancel();
    return super.close();
  }
}
