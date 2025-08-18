extension ListExtension<T> on List<T>? {
  T? getAtIndexOrNull(int index) => this != null && index < this!.length ? this![index] : null;
}
