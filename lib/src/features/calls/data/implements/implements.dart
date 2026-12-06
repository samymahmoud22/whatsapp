import 'package:clone_whatsapp_round34/src/core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/features/calls/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/calls/domain/entities/entities.dart';
import 'package:clone_whatsapp_round34/src/features/calls/domain/repositories/repositories.dart';
import 'package:dartz/dartz.dart';

class CallsRepositoryImpl implements CallsRepository {
  final CallsRemoteDataSource remoteDataSource;

  CallsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<CallEntity>>> getCalls() async {
    try {
      final calls = await remoteDataSource.getCalls();
      return Right(calls);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addCall(CallEntity call) async {
    try {
      await remoteDataSource.addCall(call);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearCalls() async {
    try {
      await remoteDataSource.clearCalls();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
