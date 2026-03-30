import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'draft_event.dart';
import 'draft_state.dart';

class DraftBloc extends Bloc<DraftEvent, DraftState> {
  DraftBloc() : super(const DraftState()) {
    on<LoadDraft>(_onLoadDraft);
    on<UpdateDraft>(_onUpdateDraft);
    on<ClearDraft>(_onClearDraft);
  }

  Future<void> _onLoadDraft(LoadDraft event, Emitter<DraftState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final title = prefs.getString('draft_title') ?? '';
    final description = prefs.getString('draft_description') ?? '';
    emit(DraftState(title: title, description: description));
  }

  Future<void> _onUpdateDraft(
      UpdateDraft event, Emitter<DraftState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('draft_title', event.title);
    await prefs.setString('draft_description', event.description);
    emit(DraftState(title: event.title, description: event.description));
  }

  Future<void> _onClearDraft(ClearDraft event, Emitter<DraftState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('draft_title');
    await prefs.remove('draft_description');
    emit(const DraftState());
  }
}