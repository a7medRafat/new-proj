import 'package:flutter_bloc/flutter_bloc.dart';

class NavigationIndexCubit extends Cubit<int> {
  NavigationIndexCubit() : super(0);

  int index = 0;

  changeIndex(int newIndex) {
    index = newIndex;
    emit(index);
  }
}
