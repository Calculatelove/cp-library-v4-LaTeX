std::mt19937_64 mtrand{std::random_device{}()};
int rand(int l, int r) {
    return std::uniform_int_distribution<int>(l, r)(mtrand);
}