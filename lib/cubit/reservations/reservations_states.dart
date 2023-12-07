abstract class ReservationsStates {}

class ReservationsInitState extends ReservationsStates {}

class AddReservationSuccessState extends ReservationsStates {
  AddReservationSuccessState({required this.message});
  String message;
}

class AddReservationErrorState extends ReservationsStates {
  AddReservationErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class AddReservationLoadingState extends ReservationsStates {}

class GetReservationsSuccessState extends ReservationsStates {
  GetReservationsSuccessState({required this.message});
  String message;
}

class GetReservationsErrorState extends ReservationsStates {
  GetReservationsErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetReservationsLoadingState extends ReservationsStates {}
