import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'marshal_locator.dart';

sealed class LocationEvent extends Equatable {
  const LocationEvent();

  @override
  List<Object?> get props => const [];
}

/// The report form opened, or the user asked again.
final class LocationRequested extends LocationEvent {
  const LocationRequested();
}

sealed class LocationState extends Equatable {
  const LocationState();

  @override
  List<Object?> get props => const [];
}

final class LocationIdle extends LocationState {
  const LocationIdle();
}

final class LocationLocating extends LocationState {
  const LocationLocating();
}

/// What the device answered: a position, or why there is none.
final class LocationKnown extends LocationState {
  const LocationKnown(this.result);

  final LocationResult result;

  @override
  List<Object?> get props => [result];
}

/// The position for the report form. It only asks the port; whether the
/// device has the capability, and how it gets it, is the adapter's business.
class LocationBloc extends Bloc<LocationEvent, LocationState> {
  LocationBloc(this._locator) : super(const LocationIdle()) {
    on<LocationRequested>(_onRequested);
  }

  final MarshalLocator _locator;

  Future<void> _onRequested(LocationRequested event, Emitter<LocationState> emit) async {
    if (state is LocationLocating) return;
    emit(const LocationLocating());
    emit(LocationKnown(await _locator.currentPosition()));
  }
}
