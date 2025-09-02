import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/services/http/http_service.dart';
import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'addon_repository.dart';


class SupabaseAddonRepository implements AddonRepository {
  final Ref ref;
  final SupabaseClient supabase;
  final HttpService httpService;

  SupabaseAddonRepository(this.ref, this.supabase, this.httpService);

  @override
  Future<Either<Failure, List<AddOnModel>>> getAddonsApi({
    required int serviceId,
  }) async {
    try {
      final response = await httpService.post(
        url: '/get_addons',
        data: {
          'service_id': serviceId,
        },
      );

      return response.fold(
            (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
            (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null) {
            final List<dynamic> dataList = success.data['addons'] ?? [];
            debugPrint('Parsed addons count: ${dataList.length}');
            final addons = dataList.map((item) => AddOnModel.fromMap(item as Map<String, dynamic>)).toList();
            return Right(addons);
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred while fetching addons: $e', 500));
    }
  }

  @override
  Future<Either<Failure, List<AddOnModel>>> fetchAddons(
      int serviceId, String userId) async {
    try {
      final response = await supabase
          .rpc('get_addons', params: {'_user_id': userId})
          .eq('service_id', serviceId)
          .select()
          .order('created_at', ascending: false);

      final addOns =
      response.map<AddOnModel>((e) => AddOnModel.fromMap(e)).toList();
      return Right(addOns);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

}