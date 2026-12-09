import 'package:attendance_app/features/manager/data/models/work_location_model.dart';
import 'package:equatable/equatable.dart';

abstract class WorkLocationsState extends Equatable {
  const WorkLocationsState();

  @override
  List<Object?> get props => [];
}

class WorkLocationsInitial extends WorkLocationsState {}

class WorkLocationsLoading extends WorkLocationsState {}

class WorkLocationsLoaded extends WorkLocationsState {
  final List<WorkLocationModel> locations;
  final bool isSubmitting;
  final String? feedbackMessage;
  final bool isErrorFeedback;

  const WorkLocationsLoaded({
    required this.locations,
    this.isSubmitting = false,
    this.feedbackMessage,
    this.isErrorFeedback = false,
  });

  WorkLocationsLoaded copyWith({
    List<WorkLocationModel>? locations,
    bool? isSubmitting,
    String? feedbackMessage,
    bool? isErrorFeedback,
  }) {
    return WorkLocationsLoaded(
      locations: locations ?? this.locations,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      feedbackMessage: feedbackMessage,
      isErrorFeedback: isErrorFeedback ?? false,
    );
  }

  @override
  List<Object?> get props => [
    locations,
    isSubmitting,
    feedbackMessage,
    isErrorFeedback,
  ];
}

class WorkLocationsFailure extends WorkLocationsState {
  final String message;

  const WorkLocationsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
