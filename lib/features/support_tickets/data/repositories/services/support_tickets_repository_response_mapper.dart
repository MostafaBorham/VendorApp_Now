import 'package:nowdelivery_vendor_app/features/support_tickets/data/datasources/vendor_support_tickets_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/support_tickets_response_parser.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/exceptions/vendor_support_tickets_exception.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_ticket_thread.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_tickets_page.dart';

class SupportTicketsRepositoryResponseMapper {
  const SupportTicketsRepositoryResponseMapper();

  SupportTicketsPage mapPage(VendorSupportTicketsApiResponse response) {
    _throwIfUnsuccessful(response);
    final parsed = parseTicketsListResponse(response.body['data']);
    return SupportTicketsPage(
      tickets: parsed.tickets,
      hasMore: parsed.hasMore,
      stats: parsed.stats,
    );
  }

  SupportTicketThread mapThread(VendorSupportTicketsApiResponse response) {
    _throwIfUnsuccessful(response);
    return parseTicketThread(response.body['data']);
  }

  void _throwIfUnsuccessful(VendorSupportTicketsApiResponse response) {
    if (response.statusCode == 401) {
      throw const VendorSupportTicketsException(null, 401);
    }

    if (response.isSuccess) {
      return;
    }

    throw VendorSupportTicketsException(
      _responseMessage(response.body),
      response.statusCode,
    );
  }

  String? _responseMessage(Map<String, dynamic> body) {
    final message = body['message'];
    return message is String ? message : null;
  }
}
