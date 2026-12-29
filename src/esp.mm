#include "offsets.hpp"
#include <cmath>
#include <vector>
#include <os/log.h>

struct Vec2 { float x, y; };
struct Vec3 { float x, y, z; };
struct Mat4 { float m[16]; };

namespace {
template <typename T>
T rd(uintptr_t addr) { return *reinterpret_cast<T*>(addr); }

bool w2s(const Mat4& vm, const Vec3& w, Vec2& out, float& w_out,
         float sw, float sh) {
    const float* m = vm.m;
    float cx = w.x*m[0] + w.y*m[4] + w.z*m[8]  + m[12];
    float cy = w.x*m[1] + w.y*m[5] + w.z*m[9]  + m[13];
    float cw = w.x*m[3] + w.y*m[7] + w.z*m[11] + m[15];
    if (cw < 0.01f) return false;
    w_out = cw;
    float inv = 1.0f / cw;
    out.x = (cx * inv * 0.5f + 0.5f) * sw;
    out.y = (0.5f - cy * inv * 0.5f) * sh;
    return true;
}

struct Entity { uintptr_t ptr; Vec3 pos; int team; float hp; bool dead; };

std::vector<Entity> walk_entities(uintptr_t list_ptr, int local_team) {
    std::vector<Entity> out;
    if (!list_ptr) return out;
    uintptr_t items = rd<uintptr_t>(list_ptr + off::fld_ListItems);
    int size = rd<int>(list_ptr + off::fld_ListSize);
    if (!items || size <= 0 || size > 512) return out;
    out.reserve((size_t)size);
    for (int i = 0; i < size; ++i) {
        uintptr_t e = rd<uintptr_t>(items + i * sizeof(void*));
        if (!e) continue;
        Entity ent{};
        ent.ptr  = e;
        ent.pos  = rd<Vec3>(e + off::fld_Position);
        ent.team = rd<int>(e + off::fld_Team);
        ent.hp   = rd<float>(e + off::fld_Health);
        ent.dead = rd<uint8_t>(e + off::fld_IsDead) != 0;
        if (ent.dead || ent.hp <= 0.0f) continue;
        if (ent.team == local_team) continue;
        out.push_back(ent);
    }
    return out;
}
}

void ESP_Render(uintptr_t list_ptr, int local_team,
                const Mat4& vm, float sw, float sh) {
    auto ents = walk_entities(list_ptr, local_team);
    for (const auto& e : ents) {
        Vec2 s{}; float w = 0.0f;
        if (!w2s(vm, e.pos, s, w, sw, sh)) continue;
        if (s.x < 0 || s.y < 0 || s.x > sw || s.y > sh) continue;
        float h = 200.0f / w;
        float wd = h * 0.5f;
        os_log(OS_LOG_DEFAULT,
               "[olliE] esp box=(%.1f,%.1f,%.1f,%.1f) hp=%.0f depth=%.1f",
               s.x - wd, s.y - h, wd * 2, h, e.hp, w);
    }
}
