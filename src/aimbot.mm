#include "offsets.hpp"
#include <cmath>

struct Vec3 { float x, y, z; };

struct AimbotCfg {
    float fov_deg = 15.0f;
    float smooth  = 4.0f;
    float max_deg_tick = 30.0f;
    bool  enabled = false;
};

namespace {
template <typename T> T rd(uintptr_t addr) { return *reinterpret_cast<T*>(addr); }
template <typename T> void wr(uintptr_t addr, T v) { *reinterpret_cast<T*>(addr) = v; }

float angle_delta(const Vec3& from, const Vec3& to) {
    Vec3 d{to.x - from.x, to.y - from.y, to.z - from.z};
    float len = std::sqrt(d.x*d.x + d.y*d.y + d.z*d.z);
    if (len < 1e-4f) return 180.0f;
    float yaw = std::atan2(d.x, d.z) * 57.2957795f;
    float pitch = std::asin(d.y / len) * 57.2957795f;
    return std::sqrt(yaw*yaw + pitch*pitch);
}
}

void Aimbot_Tick(AimbotCfg& cfg,
                 uintptr_t list_ptr,
                 int local_team,
                 const Vec3& cam_pos,
                 uintptr_t aim_angle_addr) {
    if (!cfg.enabled || !list_ptr) return;
    uintptr_t items = rd<uintptr_t>(list_ptr + off::fld_ListItems);
    int size = rd<int>(list_ptr + off::fld_ListSize);
    if (!items || size <= 0 || size > 512) return;

    uintptr_t best_ptr = 0;
    Vec3 best_pos{};
    float best_delta = cfg.fov_deg;

    for (int i = 0; i < size; ++i) {
        uintptr_t e = rd<uintptr_t>(items + i * sizeof(void*));
        if (!e) continue;
        if (rd<int>(e + off::fld_Team) == local_team) continue;
        if (rd<uint8_t>(e + off::fld_IsDead)) continue;
        if (rd<float>(e + off::fld_Health) <= 0.0f) continue;
        Vec3 p = rd<Vec3>(e + off::fld_Position);
        float d = angle_delta(cam_pos, p);
        if (d < best_delta) { best_delta = d; best_ptr = e; best_pos = p; }
    }
    if (!best_ptr) return;

    Vec3 dir{best_pos.x - cam_pos.x, best_pos.y - cam_pos.y, best_pos.z - cam_pos.z};
    float len = std::sqrt(dir.x*dir.x + dir.y*dir.y + dir.z*dir.z);
    if (len < 1e-4f) return;
    float yaw = std::atan2(dir.x, dir.z) * 57.2957795f;
    float pitch = std::asin(dir.y / len) * 57.2957795f;

    Vec3 cur = rd<Vec3>(aim_angle_addr);
    cur.x += (yaw - cur.x) / cfg.smooth;
    cur.y += (pitch - cur.y) / cfg.smooth;

    Vec3 delta{cur.x - yaw, cur.y - pitch, 0};
    float step = std::sqrt(delta.x*delta.x + delta.y*delta.y);
    if (step > cfg.max_deg_tick) {
        float k = cfg.max_deg_tick / step;
        cur.x = yaw + delta.x * k;
        cur.y = pitch + delta.y * k;
    }
    wr<Vec3>(aim_angle_addr, cur);
}
