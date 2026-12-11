#include <cstdio>
#include <optional>
#include <vector>
#include <thread>
#include <numeric>
#include <map>
#include <string>
#include <algorithm>
#include <atomic>
int main(){ std::vector<int> v(100000); std::iota(v.begin(),v.end(),1); std::atomic<long long> s{0};
  std::vector<std::thread> t; for(int k=0;k<4;k++) t.emplace_back([&,k]{ long long a=0; for(size_t i=k;i<v.size();i+=4) a+=v[i]; s+=a; }); for(auto&x:t) x.join();
  std::map<std::string,int> m{{"b",2},{"a",1}}; std::optional<int> o=m.count("a")?std::optional<int>(m["a"]):std::nullopt; std::sort(v.rbegin(),v.rend());
  printf("OK_GG c++17 sum=%lld opt=%d max=%d\n",(long long)s,*o,v[0]); return s==5000050000LL?0:1; }
