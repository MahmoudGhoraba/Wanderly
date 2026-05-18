import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/shared/models/user_model.dart';

part 'search_filters_provider.g.dart';

enum SearchSortOption {
  nearest,
  highestRated,
  mostPopular,
  superUserFirst,
}

class SearchFiltersState {
  const SearchFiltersState({
    required this.budgetRange,
    required this.minRating,
    required this.maxDistanceKm,
    required this.sortOption,
  });

  final String budgetRange;
  final double minRating;
  final double maxDistanceKm;
  final SearchSortOption sortOption;

  SearchFiltersState copyWith({
    String? budgetRange,
    double? minRating,
    double? maxDistanceKm,
    SearchSortOption? sortOption,
  }) {
    return SearchFiltersState(
      budgetRange: budgetRange ?? this.budgetRange,
      minRating: minRating ?? this.minRating,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      sortOption: sortOption ?? this.sortOption,
    );
  }
}

@riverpod
class SearchFilters extends _$SearchFilters {
  @override
  SearchFiltersState build() {
    final user = ref.watch(currentUserProvider).valueOrNull;
    return _fromUser(user);
  }

  void setBudgetRange(String value) {
    state = state.copyWith(budgetRange: value);
  }

  void setMinRating(double value) {
    state = state.copyWith(minRating: value);
  }

  void setMaxDistanceKm(double value) {
    state = state.copyWith(maxDistanceKm: value);
  }

  void setSortOption(SearchSortOption option) {
    state = state.copyWith(sortOption: option);
  }

  void resetToUser(UserModel? user) {
    state = _fromUser(user);
  }

  SearchFiltersState _fromUser(UserModel? user) {
    return SearchFiltersState(
      budgetRange: user?.budgetRange ?? '',
      minRating: user?.minRating ?? 0,
      maxDistanceKm: user?.maxDistanceKm ?? 500,
      sortOption: SearchSortOption.nearest,
    );
  }
}
