import 'package:clone_whatsapp_round34/src/features/status/data/implements/implements.dart';
import 'package:clone_whatsapp_round34/src/features/status/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/bloc/status_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/bloc/status_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late StatusCubit statusCubit;
  late StatusRepositoryImpl statusRepository;

  setUp(() {
    statusRepository = StatusRepositoryImpl(
      remoteDataSource: StatusRemoteDataSourceImpl(),
    );
    statusCubit = StatusCubit(statusRepository: statusRepository);
  });

  tearDown(() {
    statusCubit.close();
  });

  group('StatusCubit Tests', () {
    test('initial state has empty statuses', () {
      expect(statusCubit.state.status, equals(StatusLoadingStatus.initial));
      expect(statusCubit.state.statuses, isEmpty);
    });

    test('fetchStatuses loads statuses properly', () async {
      await statusCubit.fetchStatuses();

      expect(statusCubit.state.status, equals(StatusLoadingStatus.loaded));
      expect(statusCubit.state.statuses.isNotEmpty, isTrue);
      expect(statusCubit.state.myStatus, isNotNull);
      expect(statusCubit.state.recentStatuses.isNotEmpty, isTrue);
    });

    test('addTextStatus adds a story to my status', () async {
      await statusCubit.fetchStatuses();
      final initialStoriesCount =
          statusCubit.state.myStatus?.stories.length ?? 0;

      await statusCubit.addTextStatus('New story test', 0xFF00A884);

      expect(statusCubit.state.myStatus?.stories.length,
          equals(initialStoriesCount + 1));
    });
  });
}

