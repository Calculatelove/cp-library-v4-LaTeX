// 分数类
struct frac {
    i64 p, q;
    frac(i64 _p = 0, i64 _q = 1) : p(_p), q(_q) {} // 必要时，在此处规范化分数（保证 q>0 以及 p,q 最简）

    frac operator + (frac rhs) const {
        return frac(p * rhs.q + rhs.p * q, q * rhs.q);
    }
    frac operator - (frac rhs) const {
        return frac(p * rhs.q - rhs.p * q, q * rhs.q);
    }
    frac operator * (frac rhs) const {
        return frac(p * rhs.p, q * rhs.q);
    }
    frac operator / (frac rhs) const {
        return frac(p * rhs.q, q * rhs.p);
    }

    auto operator <=> (frac rhs) const { // 比较大小时，必须保证 q>0
        return i128(p) * rhs.q <=> i128(rhs.p) * q;
    }
    auto operator == (frac rhs) const {
        return i128(p) * rhs.q == i128(rhs.p) * q;
    }

    friend std::ostream &operator << (std::ostream &os, frac x) {
        i64 g = std::gcd(x.p, x.q);
        return os << x.p / g << '/' << x.q / g;
    }
};