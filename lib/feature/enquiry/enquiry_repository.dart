import 'dart:typed_data';

import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/provider/supabase_storage_provider.dart';
import 'package:bookmytask/core/services/http/http_service.dart';
import 'package:bookmytask/core/services/http/http_service_provider.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final enquiryRepositoryProvider = Provider<EnquiryRepository>((ref) {
  return EnquiryRepositoryImpl(
      httpService: ref.watch(httpServiceProvider),
      supabaseStorage: ref.watch(supabaseStorageProvider));
});

abstract class EnquiryRepository {
  Future<Either<Failure, bool>> submitEnquiry(
    ServiceEnquiryRequest enquiryRequest,
  );
  Future<Either<Failure, bool>> uploadEnquiryMedia(
    Uint8List fileBytes,
    String filePath,
  );
}

class EnquiryRepositoryImpl implements EnquiryRepository {
  EnquiryRepositoryImpl(
      {required this.httpService, required this.supabaseStorage});
  final HttpService httpService;
  final SupabaseStorageClient supabaseStorage;

  @override
  Future<Either<Failure, bool>> submitEnquiry(
      ServiceEnquiryRequest enquiryRequest) async {
    final response = await httpService.post(
      url: '/submit_enquiry',
      data: enquiryRequest.toJson(),
    );
    return response.fold(
      (failure) => Left(Failure(failure.toString(), 0)),
      (response) => Right(response.status),
    );
  }

  @override
  Future<Either<Failure, bool>> uploadEnquiryMedia(
    Uint8List fileBytes,
    String filePath,
  ) async {
    try {
      await supabaseStorage
          .from('enquiry_media')
          .uploadBinary(filePath, fileBytes);
      return const Right(true);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }
}
