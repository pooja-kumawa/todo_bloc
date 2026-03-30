import 'package:equatable/equatable.dart';

abstract class DraftEvent extends Equatable {
  const DraftEvent();
  @override
  List<Object?> get props => [];
}

class UpdateDraft extends DraftEvent {
  final String title;
  final String description;
  const UpdateDraft({required this.title, required this.description});
  @override
  List<Object?> get props => [title, description];
}

class ClearDraft extends DraftEvent {}

class LoadDraft extends DraftEvent {}