import 'package:equatable/equatable.dart';

abstract class FilterEvent extends Equatable {
  const FilterEvent();
  @override
  List<Object?> get props => [];
}

class UpdateSearch extends FilterEvent {
  final String query;
  const UpdateSearch(this.query);
  @override
  List<Object?> get props => [query];
}

class UpdateStatusFilter extends FilterEvent {
  final String? status; // null = "All"
  const UpdateStatusFilter(this.status);
  @override
  List<Object?> get props => [status];
}