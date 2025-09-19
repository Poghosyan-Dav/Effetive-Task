import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

extension BlocTransform on Bloc {
  /// This method will transform some of bloc event streams.
  EventTransformer<T> debounce<T>(Duration duration) {
    return (events, mapper) => events.debounceTime(duration).flatMap(mapper);
  }

  /// This method will debounce events but allow the first event to pass immediately
  EventTransformer<T> debounce2<T>(Duration duration) {
    return (events, mapper) {
      return events.exhaustMap((event) {
        // Emit the first event immediately, then debounce subsequent events
        return Rx.concat([
          Stream.value(event), // Emit the first event immediately
          events.debounceTime(duration).skip(1), // Debounce subsequent events
        ]).flatMap(mapper);
      });
    };
  }

  EventTransformer<T> delay<T>(Duration duration) {
    return (events, mapper) => events.delay(duration).flatMap(mapper);
  }

  EventTransformer<T> throttleTime<T>(Duration duration) {
    return (events, mapper) => events.throttleTime(duration).flatMap(mapper);
  }
}
