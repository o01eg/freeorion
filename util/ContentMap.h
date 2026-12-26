#ifndef ContentMap_h_
#define ContentMap_h_

#include <string_view>
#include <unordered_map>

struct hasher {
    using is_transparent = void;

    [[nodiscard]] size_t operator()(std::string_view key) const noexcept
    { return std::hash<std::string_view>{}(key); }

    [[nodiscard]] size_t operator()(const char* key) const noexcept
    { return std::hash<std::string_view>{}(std::string_view{key}); }
};

template <typename T>
using ContentMap = std::unordered_map<std::string, const T, hasher, std::equal_to<>>;

template <typename T, typename TArgs>
[[nodiscard]] ContentMap<T> ToContentMap(std::unordered_map<std::string, TArgs>&& map_args) {
    ContentMap<T> retval;
    for (auto&& [name, args] : map_args) {
        retval.emplace(std::piecewise_construct,
            std::forward_as_tuple(std::move(name)),
            std::move(args));
    }
    return retval;
}

#endif
