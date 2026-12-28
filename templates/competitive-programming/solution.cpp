#include <iostream>
#include <vector>

using ll = long long;

void solve() {
    int n = 0;
    if (!(std::cin >> n)) return;
    ll sum = 0;
    for (int i = 0; i < n; ++i) {
        ll x = 0;
        std::cin >> x;
        sum += x;
    }
    std::cout << sum << '\n';
}

int main() {
    std::ios::sync_with_stdio(false);
    std::cin.tie(nullptr);
    solve();
    return 0;
}
