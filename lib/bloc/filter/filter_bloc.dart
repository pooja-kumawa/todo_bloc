import 'package:flutter_bloc/flutter_bloc.dart';
import 'filter_event.dart';
import 'filter_state.dart';

class FilterBloc extends Bloc<FilterEvent, FilterState> {
  FilterBloc() : super(const FilterState()) {
    on<UpdateSearch>((event, emit) {
      emit(FilterState(
          searchQuery: event.query, statusFilter: state.statusFilter));
    });
    on<UpdateStatusFilter>((event, emit) {
      emit(FilterState(
          searchQuery: state.searchQuery, statusFilter: event.status));
    });
  }
}