std::mt19937_64 mtrand{std::random_device{}()};
double rand(double l, double r) {
    return std::uniform_real_distribution<double>(l, r)(mtrand);
}