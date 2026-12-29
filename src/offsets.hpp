#pragma once
#include <cstdint>

namespace off {
    // Имя образа цели. Unity il2cpp iOS = "UnityFramework".
    inline constexpr const char* kImage = "UnityFramework";

    // Имена классов из IL2CPP-дампа. // FILL после дампа.
    inline constexpr const char* kAssembly    = "Assembly-CSharp.dll";
    inline constexpr const char* kPlayerClass = "";   // FILL: "Player"
    inline constexpr const char* kCameraClass = "";   // FILL: "CameraController"
    inline constexpr const char* kGameClass   = "";   // FILL: "GameManager"

    // Оффсеты полей сущности. // FILL после дампа.
    inline constexpr uintptr_t fld_Position    = 0;
    inline constexpr uintptr_t fld_Team        = 0;
    inline constexpr uintptr_t fld_Health      = 0;
    inline constexpr uintptr_t fld_IsDead      = 0;
    inline constexpr uintptr_t fld_Name        = 0;

    // Список сущностей и локальный игрок.
    inline constexpr uintptr_t fld_EntityList  = 0;
    inline constexpr uintptr_t fld_LocalPlayer = 0;

    // Камера.
    inline constexpr uintptr_t fld_ViewMatrix  = 0;
    inline constexpr uintptr_t fld_AimAngle    = 0;

    // Стандартные поля List<T> (обычно так, но проверь в dump.cs).
    inline constexpr uintptr_t fld_ListItems   = 0x10;
    inline constexpr uintptr_t fld_ListSize    = 0x18;
}
