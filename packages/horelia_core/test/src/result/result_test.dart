import 'package:horelia_core/horelia_core.dart';
import 'package:test/test.dart';

void main() {
  const failure = NotFoundFailure();

  group('Result', () {
    test('success exposes its value', () {
      const result = Result<int>.success(7);

      expect(result, isA<Success<int>>());
      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.valueOrNull, 7);
      expect(result.failureOrNull, isNull);
    });

    test('failure exposes its failure', () {
      const result = Result<int>.failure(failure);

      expect(result, isA<Failure<int>>());
      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, failure);
    });

    test('fold calls the matching branch', () {
      String describe(Result<int> result) => result.fold(
        onSuccess: (value) => 'value $value',
        onFailure: (failure) => 'failure $failure',
      );

      expect(describe(const Success(2)), 'value 2');
      expect(describe(const Failure(failure)), 'failure NotFoundFailure');
    });

    test('map transforms a success and keeps a failure', () {
      expect(const Success(2).map((value) => value * 10), const Success(20));
      expect(
        const Failure<int>(failure).map((value) => value * 10),
        const Failure<int>(failure),
      );
    });

    test('flatMap chains operations that can fail', () {
      Result<int> half(int value) => value.isEven
          ? Success(value ~/ 2)
          : const Failure(UnexpectedFailure());

      expect(const Success(4).flatMap(half), const Success(2));
      expect(
        const Success(3).flatMap(half),
        const Failure<int>(UnexpectedFailure()),
      );
      expect(
        const Failure<int>(failure).flatMap(half),
        const Failure<int>(failure),
      );
    });

    group('guard', () {
      AppFailure toNetwork(Object error, StackTrace stackTrace) =>
          NetworkFailure(cause: error, stackTrace: stackTrace);

      test('wraps a synchronous value', () async {
        final result = await Result.guard(() => 5, onError: toNetwork);

        expect(result, const Success(5));
      });

      test('wraps an asynchronous value', () async {
        final result = await Result.guard(() async => 'ok', onError: toNetwork);

        expect(result, const Success('ok'));
      });

      test('turns a thrown error into a failure', () async {
        final error = Exception('offline');

        final result = await Result.guard<int>(
          () => throw error,
          onError: toNetwork,
        );

        expect(result, const Failure<int>(NetworkFailure()));
        expect(result.failureOrNull?.cause, same(error));
        expect(result.failureOrNull?.stackTrace, isNotNull);
      });
    });

    test('equality, hash code and toString', () {
      expect(const Success(1), const Success(1));
      expect(const Success(1).hashCode, const Success(1).hashCode);
      expect(const Success(1), isNot(const Success(2)));
      expect(const Failure<int>(failure), const Failure<int>(failure));
      expect(
        const Failure<int>(failure).hashCode,
        const Failure<int>(failure).hashCode,
      );
      expect(
        const Failure<int>(failure),
        isNot(const Failure<int>(NetworkFailure())),
      );
      expect(const Success(1).toString(), 'Success(1)');
      expect(
        const Failure<int>(failure).toString(),
        'Failure(NotFoundFailure)',
      );
    });
  });
}
