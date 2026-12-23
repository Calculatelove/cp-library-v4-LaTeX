const i64 inf = 1e18;

struct Func {
    i64 k, b;
    i64 operator() (i64 x) const {
        return k * x + b;
    }
};

// 李超线段树
namespace SGT {
    const int pond = 10001000;

    int nodeCount;
    struct node {
        int lc, rc;
        Func f;
    } t[pond];

    void init() {
        nodeCount = 0;
        t[0].f = Func(0, inf);
    }

    int newnode() {
        int p = ++ nodeCount;
        t[p].lc = t[p].rc = 0, t[p].f = Func(0, inf);
        return p;
    }

    void insert(int &p, int l, int r, Func f) {
        if (!p) p = newnode();
        int mid = (l + r) >> 1;
        if (t[p].f(mid) > f(mid)) {
            std::swap(t[p].f, f);
        }
        if (l == r) return;
        if (t[p].f(l) > f(l)) {
            insert(t[p].lc, l, mid, f);
        } else if (t[p].f(r) > f(r)) {
            insert(t[p].rc, mid + 1, r, f);
        }
    }

    i64 ask(int p, int l, int r, int x) {
        if (!p) return inf;
        int mid = (l + r) >> 1;
        return std::min(t[p].f(x), x <= mid ? ask(t[p].lc, l, mid, x) : ask(t[p].rc, mid + 1, r, x));
    }
}