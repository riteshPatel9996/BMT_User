import 'dart:convert';
import 'package:bookmytask/core/config/config.dart';
import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/feature/payment/repository/payment_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/http/http_service.dart';
import '../../task/models/booking_model.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final SupabaseClient supabaseDatabase;
  final HttpService httpService;

  PaymentRepositoryImpl(
      {required this.httpService, required this.supabaseDatabase});


  //for testing the  payment integration
  @override
  Stream<BookingModel?> streamBookingStatus({
    required int bookingId,
    required String status,
  }) {
    return supabaseDatabase
        .from('bookings')
        .stream(primaryKey: ['id'])
        .map((data) {
      for (final booking in data) {
        if (booking['id'] == bookingId && booking['status'] == status) {
          return BookingModel.fromJson(booking);
        }
      }
      return null;
    });
  }


  @override
  Future<Either<Failure, Map<String, dynamic>>> createRazorpayOrder({
    required int amount,
  }) async {
    try {
      const keyId = Config.razorPayKeyId;
      const keySecret = Config.razorPayKeySecret;

      final auth = base64Encode(utf8.encode('$keyId:$keySecret'));

      // Create a separate Dio instance for external APIs (without baseUrl)
      final dio = Dio();

      // Add logging to see what we're sending
      debugPrint('Request URL: https://api.razorpay.com/v1/orders');
      debugPrint('Request Data: ${jsonEncode({
        "amount": amount,
        "currency": "INR",
      })}');
      debugPrint('Authorization: Basic $auth');

      final response = await dio.post(
        'https://api.razorpay.com/v1/orders',
        data: {
          "amount": amount,
          "currency": "INR",
          "receipt": "receipt_${DateTime.now().millisecondsSinceEpoch}",
        },
        options: Options(
          headers: {
            'Authorization': 'Basic $auth',
            'Content-Type': 'application/json',
          },
          // This will prevent Dio from throwing on 400 errors
          validateStatus: (status) => status! < 500,
        ),
      );

      debugPrint('Response Status: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');

      if (response.statusCode == 200) {
        if (response.data != null && response.data['id'] != null && response.data['amount'] != null) {
          return Right({
            'order_id': response.data['id'],
            'amount': response.data['amount'],
          });
        } else {
          return const Left(Failure('Invalid response from Razorpay', 500));
        }
      } else {
        // Handle 400 error with specific message from Razorpay
        return Left(Failure('Razorpay API Error: ${response.data}', response.statusCode!));
      }

    } on DioException catch (e) {
      debugPrint('Razorpay Order API Error: ${e.response?.data}');
      debugPrint('Error Status Code: ${e.response?.statusCode}');
      return Left(Failure('Razorpay API Error: ${e.response?.data ?? e.message}', e.response?.statusCode ?? 500));
    } catch (e) {
      debugPrint('Exception while creating Razorpay order: $e');
      return Left(Failure('Exception while creating Razorpay order: $e', 500));
    }
  }

  @override
  Future<Either<Failure, bool>> updateBookingStatus({
    required int bookingId,
    required String status,
  }) async {
    try {
      final response = await supabaseDatabase
          .from('bookings')
          .update({'status': status})
          .eq('id', bookingId)
          .select();

      if (response.isEmpty) {
        return const Left(Failure('Booking not found or not updated', 404));
      }
      return const Right(true);
    } catch (e) {
      return Left(Failure('Error updating booking status: $e', 500));
    }
  }



}