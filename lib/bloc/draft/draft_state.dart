import 'package:equatable/equatable.dart';

class DraftState extends Equatable {
  final String title;
  final String description;

  const DraftState({this.title = '', this.description = ''});

  @override
  List<Object?> get props => [title, description];
}