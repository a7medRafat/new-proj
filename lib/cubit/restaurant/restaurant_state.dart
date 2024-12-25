part of 'restaurant_cubit.dart';

enum RestaurantStatus {
  initial,
  loading,
  loaded,
  error,
}

extension RestaurantStatusX on RestaurantState {
  bool get isInitial => status == RestaurantStatus.initial;
  bool get isLoading => status == RestaurantStatus.loading;
  bool get isLoaded => status == RestaurantStatus.loaded;
  bool get isError => status == RestaurantStatus.error;
}

@immutable
class RestaurantState {
  final RestaurantStatus status;
  final List<BranchModel>? branches;
  final String? errorMessage;
  final int? statusCode;

  const RestaurantState({
    required this.status,
    this.branches,
    this.errorMessage,
    this.statusCode,
  });

  RestaurantState copyWith({
    RestaurantStatus? status,
    List<BranchModel>? branches,
    String? errorMessage,
    int? statusCode,
  }) {
    return RestaurantState(
      status: status ?? this.status,
      branches: branches ?? this.branches,
      errorMessage: errorMessage ?? this.errorMessage,
      statusCode: statusCode ?? this.statusCode,
    );
  }

  @override
  String toString() =>
      'RestaurantState(status: $status, branches: $branches, errorMessage: $errorMessage, statusCode: $statusCode)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is RestaurantState &&
        other.status == status &&
        listEquals(other.branches, branches) &&
        other.errorMessage == errorMessage &&
        other.statusCode == statusCode;
  }

  @override
  int get hashCode =>
      status.hashCode ^
      branches.hashCode ^
      errorMessage.hashCode ^
      statusCode.hashCode;
}
