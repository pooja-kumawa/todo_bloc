import 'package:equatable/equatable.dart';

class FilterState extends Equatable {
  final String searchQuery;
  final String? statusFilter; // null = show all

  const FilterState({this.searchQuery = '', this.statusFilter});

  @override
  List<Object?> get props => [searchQuery, statusFilter];
}