import 'package:clone_whatsapp_round34/src/core/enums/app_enums.dart';
import 'package:clone_whatsapp_round34/src/features/calls/data/implements/implements.dart';
import 'package:clone_whatsapp_round34/src/features/calls/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/bloc/calls_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/bloc/calls_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CallsCubit callsCubit;
  late CallsRepositoryImpl callsRepository;

  setUp(() {
    callsRepository = CallsRepositoryImpl(
      remoteDataSource: CallsRemoteDataSourceImpl(),
    );
    callsCubit = CallsCubit(callsRepository: callsRepository);
  });

  tearDown(() {
    callsCubit.close();
  });

  group('CallsCubit Tests', () {
    test('initial state has empty calls list', () {
      expect(callsCubit.state.status, equals(CallsLoadingStatus.initial));
      expect(callsCubit.state.calls, isEmpty);
    });

    test('fetchCalls loads call logs successfully', () async {
      await callsCubit.fetchCalls();

      expect(callsCubit.state.status, equals(CallsLoadingStatus.loaded));
      expect(callsCubit.state.calls.isNotEmpty, isTrue);
    });

    test('clearCalls empties the call logs', () async {
      await callsCubit.fetchCalls();
      expect(callsCubit.state.calls.isNotEmpty, isTrue);

      await callsCubit.clearCalls();
      expect(callsCubit.state.calls, isEmpty);
    });

    test('logOutgoingCall and updateLatestCallDuration update call entry',
        () async {
      await callsCubit.fetchCalls();
      final countBefore = callsCubit.state.calls.length;

      await callsCubit.logOutgoingCall(
        callerName: 'Ahmed Ali',
        callType: CallType.video,
      );
      expect(callsCubit.state.calls.length, equals(countBefore + 1));
      expect(callsCubit.state.calls.first.callerName, equals('Ahmed Ali'));
      expect(callsCubit.state.calls.first.duration, equals('00:00'));

      await callsCubit.updateLatestCallDuration('00:15');
      expect(callsCubit.state.calls.length, equals(countBefore + 1));
      expect(callsCubit.state.calls.first.duration, equals('00:15'));
    });
  });
}

