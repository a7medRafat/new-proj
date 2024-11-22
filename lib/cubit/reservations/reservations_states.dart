abstract class ReservationsStates {}

class ReservationsInitState extends ReservationsStates {}

class AddReservationSuccessState extends ReservationsStates {
  AddReservationSuccessState({required this.message});
  String message;
}

class AddReservationErrorState extends ReservationsStates {
  AddReservationErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class AddReservationLoadingState extends ReservationsStates {}

class GetReservationsSuccessState extends ReservationsStates {
  GetReservationsSuccessState({required this.message});
  String message;
}

class GetReservationsErrorState extends ReservationsStates {
  GetReservationsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetReservationsLoadingState extends ReservationsStates {}

class GetReservationDetailsSuccessState extends ReservationsStates {
  GetReservationDetailsSuccessState({required this.message});
  String message;
}

class GetReservationDetailsErrorState extends ReservationsStates {
  GetReservationDetailsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetReservationDetailsLoadingState extends ReservationsStates {}

class CancelReservationSuccessState extends ReservationsStates {
  CancelReservationSuccessState({required this.message});
  String message;
}

class CancelReservationErrorState extends ReservationsStates {
  CancelReservationErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class CancelReservationLoadingState extends ReservationsStates {}
