import 'package:clone_whatsapp_round34/src/features/home/data/implements/implements.dart';
import 'package:clone_whatsapp_round34/src/features/home/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/bloc/home_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/bloc/home_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HomeCubit homeCubit;
  late HomeRepositoryImpl homeRepository;

  setUp(() {
    homeRepository =
        HomeRepositoryImpl(remoteDataSource: HomeRemoteDataSourceImpl());
    homeCubit = HomeCubit(homeRepository: homeRepository);
  });

  tearDown(() {
    homeCubit.close();
  });

  group('HomeCubit Tests', () {
    test('initial state has empty chats and initial status', () {
      expect(homeCubit.state.status, equals(HomeStatus.initial));
      expect(homeCubit.state.chats, isEmpty);
    });

    test('fetchChats loads chats and emits loaded state', () async {
      await homeCubit.fetchChats();

      expect(homeCubit.state.status, equals(HomeStatus.loaded));
      expect(homeCubit.state.chats.isNotEmpty, isTrue);
    });

    test('search filters chats based on query', () async {
      await homeCubit.fetchChats();
      await homeCubit.search('Ahmed');

      expect(
          homeCubit.state.chats.any((c) => c.name.contains('Ahmed')), isTrue);
      expect(homeCubit.state.searchQuery, equals('Ahmed'));
    });
  });
}

