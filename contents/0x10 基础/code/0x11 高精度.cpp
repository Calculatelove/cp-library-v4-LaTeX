// 高精度
struct bint : public std::vector<int> {
    bint(i64 x = 0) {
        do {
            push_back(x % 10), x /= 10;
        } while (x);
    }
    bint(const std::string &s) {
        for (int i = (int)s.size() - 1; i >= 0; i --) {
            push_back(s[i] - '0');
        }
        norm();
    }

    void norm() {
        while (size() > 1 && !back()) {
            pop_back();
        }
    }

    bool operator == (const bint &b) const = default;
    auto operator <=> (const bint &b) const {
        const auto &a = *this;
        if (a.size() != b.size()) return a.size() <=> b.size();
        for (int i = (int)a.size() - 1; i >= 0; i --)
            if (a[i] != b[i]) return a[i] <=> b[i];
        return std::strong_ordering::equal;
    }

    // 高精 + 高精
    bint operator + (const bint &b) const {
        bint c = *this;
        c.resize(std::max(size(), b.size()) + 1);
        for (int i = 0; i < b.size(); i ++) c[i] += b[i];
        for (int i = 0; i + 1 < c.size(); i ++)
            if (c[i] >= 10) c[i] -= 10, c[i + 1] ++;
        c.norm();
        return c;
    }
    // 高精 - 高精
    bint operator - (const bint &b) const {
        bint c = *this;
        for (int i = 0; i < b.size(); i ++) c[i] -= b[i];
        for (int i = 0; i + 1 < c.size(); i ++)
            if (c[i] < 0) c[i] += 10, c[i + 1] --;
        c.norm();
        return c;
    }

    // 高精 * 低精
    bint operator * (i64 b) const {
        bint c = *this;
        i64 x = 0;
        for (int i = 0; i < size(); i ++) {
            x += 1ll * c[i] * b;
            c[i] = x % 10, x /= 10;
        }
        while (x) {
            c.push_back(x % 10), x /= 10;
        }
        c.norm();
        return c;
    }
    // 高精 * 高精
    bint operator * (const bint &b) const {
        const auto &a = *this;
        bint c;
        c.resize(a.size() + b.size());
        for (int i = 0; i < a.size(); i ++) {
            for (int j = 0; j < b.size(); j ++) {
                c[i + j] += a[i] * b[j];
            }
        }
        for (int i = 0; i + 1 < c.size(); i ++) {
            c[i + 1] += c[i] / 10;
            c[i] %= 10;
        }
        c.norm();
        return c;
    }

    // 高精 / 低精（带余除法）
    std::pair<bint, i64> divmod(i64 b) const {
        bint c = *this;
        i64 r = 0;
        for (int i = (int)size() - 1; i >= 0; i --) {
            r = r * 10 + c[i];
            c[i] = r / b, r %= b;
        }
        c.norm();
        return {c, r};
    }
    // 高精 / 高精（带余除法）
    std::pair<bint, bint> divmod(const bint &b) const {
        const auto &a = *this;
        if (a < b) return {0, a};
        bint c, r;
        c.resize(a.size() - b.size() + 1);
        r.assign(a.begin() + c.size(), a.end());
        for (int i = (int)c.size() - 1; i >= 0; i --) {
            r.insert(r.begin(), a[i]), r.norm();
            while (r >= b) {
                r = r - b, c[i] ++;
            }
        }
        c.norm();
        return {c, r};
    }

    friend std::istream &operator >> (std::istream &is, bint &b) {
        std::string s;
        if (is >> s) b = bint(s);
        return is;
    }
    friend std::ostream &operator << (std::ostream &os, const bint &b) {
        for (int i = (int)b.size() - 1; i >= 0; i --) {
            os << b[i];
        }
        return os;
    }
};