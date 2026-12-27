import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/api_error.dart';

sealed class FormStatus {}

class FormIdle extends FormStatus {}

class FormLoading extends FormStatus {}

class FormSuccess extends FormStatus {}

class FormFailure extends FormStatus {
  FormFailure(this.message);
  final String message;
}

/// Loading, success and error states for one screen's request.
class FormCubit extends Cubit<FormStatus> {
  FormCubit() : super(FormIdle());

  Future<void> run(Future<void> Function() action) async {
    if (state is FormLoading) return;
    emit(FormLoading());
    try {
      await action();
      if (!isClosed) emit(FormSuccess());
    } catch (e) {
      if (!isClosed) emit(FormFailure(apiErrorMessage(e)));
    }
  }
}
