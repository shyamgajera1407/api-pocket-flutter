import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:equatable/equatable.dart';

/// Navigation payload passed from Request Builder (or History) to Response Viewer.
class ResponseViewerArgs extends Equatable {
  const ResponseViewerArgs({
    required this.request,
    this.attachAuthToken = false,
  });

  final RequestModel request;
  final bool attachAuthToken;

  @override
  List<Object?> get props => [request, attachAuthToken];
}
