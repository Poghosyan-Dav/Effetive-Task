import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

class SimpleBlocObserver extends BlocObserver {
  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    print('[BLOC_DEBUG] ${bloc.runtimeType} created');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    print('[BLOC_DEBUG] ${bloc.runtimeType} state change:');
    print('  From: ${change.currentState.runtimeType}');
    print('  To: ${change.nextState.runtimeType}');

    // Special logging for ChatBloc state changes
    if (bloc.runtimeType.toString().contains('Chat')) {
      print('[BLOC_DEBUG] ChatBloc detailed state change:');
      print('  Current state: ${change.currentState}');
      print('  Next state: ${change.nextState}');

      // Log message count changes
      final currentMessages = _getMessagesFromState(change.currentState);
      final nextMessages = _getMessagesFromState(change.nextState);

      print('  Messages count: ${currentMessages?.length ?? 0} -> ${nextMessages?.length ?? 0}');

      if (nextMessages != null && nextMessages.isNotEmpty) {
        print('  Last message: "${nextMessages.last.message}" from ${nextMessages.last.senderId}');
      }
    }
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    print('[BLOC_DEBUG] ERROR in ${bloc.runtimeType}: $error');
    print('[BLOC_DEBUG] StackTrace: $stackTrace');
  }

  List<dynamic>? _getMessagesFromState(dynamic state) {
    try {
      if (state.toString().contains('ChatState') && state.messages != null) {
        return state.messages;
      }
    } catch (e) {
      // Ignore extraction errors
    }
    return null;
  }
}
