-- ============================================================================
-- Eirvoss Color Engine
--
-- A perceptually-driven color science engine for Neovim.
--
-- Supported color spaces:
--   - sRGB
--   - Linear sRGB
--   - OKLab
--   - OKLCH
--
-- Core capabilities:
--   - Color parsing and serialization
--   - Color space conversion
--   - Gamut detection and mapping
--   - Perceptual color transformations
--   - OKLCH optimization
--   - Dynamic color generation
--   - Palette and harmony generation
--   - Color mathematics and measurement
--   - Alpha compositing and color mixing
--
-- Design principles:
--   - RGB channels are normalized to [0, 1].
--   - Perceptual transformations use OKLCH.
--   - Alpha compositing uses linear sRGB.
--   - Gamut mapping preserves lightness and hue where possible.
--   - Public functions never mutate input colors.
--   - Generated colors are returned as new values.
--
-- ============================================================================

local M = {}

local EPSILON = 1e-9
local CHROMA_EPSILON = 1e-7
local GAMUT_EPSILON = 1e-7

local floor = math.floor
local min = math.min
local max = math.max
local abs = math.abs
local sqrt = math.sqrt
local cos = math.cos
local sin = math.sin

local pi = math.pi

-- ============================================================================
-- 1. Validation and utilities
-- ============================================================================

local function clamp(value, low, high)
  return max(low, min(high, value))
end

local function is_finite(value)
  return type(value) == "number"
    and value == value
    and value ~= math.huge
    and value ~= -math.huge
end

local function assert_number(value, name)
  assert(
    is_finite(value),
    (name or "value") .. " must be a finite number"
  )
end

local function normalize_hue(h)
  return h % 360
end

local function radians(degrees)
  return degrees * pi / 180
end

local function degrees(radians_value)
  return radians_value * 180 / pi
end

local function atan2(y, x)
  if math.atan2 then
    return math.atan2(y, x)
  end

  -- Lua 5.1 compatibility.
  if x > 0 then
    return math.atan(y / x)
  elseif x < 0 and y >= 0 then
    return math.atan(y / x) + pi
  elseif x < 0 and y < 0 then
    return math.atan(y / x) - pi
  elseif x == 0 and y > 0 then
    return pi / 2
  elseif x == 0 and y < 0 then
    return -pi / 2
  end

  return 0
end

local function copy_rgb(color)
  return {
    r = color.r,
    g = color.g,
    b = color.b,
  }
end

local function copy_oklch(color)
  return {
    L = color.L,
    C = color.C,
    h = color.h,
  }
end

local function validate_rgb(color)
  assert(type(color) == "table", "color must be a table")

  assert_number(color.r, "color.r")
  assert_number(color.g, "color.g")
  assert_number(color.b, "color.b")

  assert(
    color.r >= 0 and color.r <= 1
    and color.g >= 0 and color.g <= 1
    and color.b >= 0 and color.b <= 1,
    "RGB channels must be normalized to [0, 1]"
  )

  return color
end

local function validate_oklch(color)
  assert(type(color) == "table", "OKLCH must be a table")

  assert_number(color.L, "OKLCH.L")
  assert_number(color.C, "OKLCH.C")
  assert_number(color.h, "OKLCH.h")

  return color
end

local function normalize_rgb(color)
  if type(color) == "string" then
    return M.parse(color)
  end

  return validate_rgb(color)
end

local function normalize_oklch(color)
  validate_oklch(color)

  return {
    L = clamp(color.L, 0, 1),
    C = max(0, color.C),
    h = normalize_hue(color.h),
  }
end

local function shortest_hue_delta(from, to)
  return ((to - from + 540) % 360) - 180
end

-- ============================================================================
-- 2. sRGB and Linear RGB
-- ============================================================================

local function srgb_to_linear_channel(value)
  if value <= 0.04045 then
    return value / 12.92
  end

  return ((value + 0.055) / 1.055) ^ 2.4
end

local function linear_to_srgb_channel(value)
  if value <= 0.0031308 then
    return 12.92 * value
  end

  return 1.055 * (value ^ (1 / 2.4)) - 0.055
end

function M.to_linear(color)
  local c = normalize_rgb(color)

  return {
    r = srgb_to_linear_channel(c.r),
    g = srgb_to_linear_channel(c.g),
    b = srgb_to_linear_channel(c.b),
  }
end

function M.from_linear(color)
  assert(type(color) == "table", "linear color must be a table")

  assert_number(color.r, "color.r")
  assert_number(color.g, "color.g")
  assert_number(color.b, "color.b")

  return {
    r = clamp(linear_to_srgb_channel(max(0, color.r)), 0, 1),
    g = clamp(linear_to_srgb_channel(max(0, color.g)), 0, 1),
    b = clamp(linear_to_srgb_channel(max(0, color.b)), 0, 1),
  }
end

-- ============================================================================
-- 3. Parsing and serialization
-- ============================================================================

function M.parse(hex)
  assert(type(hex) == "string", "HEX color must be a string")

  local value = hex:gsub("^#", "")

  if #value == 3 then
    value = value:sub(1, 1):rep(2)
      .. value:sub(2, 2):rep(2)
      .. value:sub(3, 3):rep(2)
  end

  assert(
    #value == 6 and value:match("^%x+$"),
    "HEX must be #RGB or #RRGGBB"
  )

  return {
    r = tonumber(value:sub(1, 2), 16) / 255,
    g = tonumber(value:sub(3, 4), 16) / 255,
    b = tonumber(value:sub(5, 6), 16) / 255,
  }
end

function M.rgb(r, g, b)
  assert_number(r, "r")
  assert_number(g, "g")
  assert_number(b, "b")

  return {
    r = clamp(r, 0, 255) / 255,
    g = clamp(g, 0, 255) / 255,
    b = clamp(b, 0, 255) / 255,
  }
end

function M.hex(color)
  local c = normalize_rgb(color)

  local function channel(value)
    return floor(clamp(value, 0, 1) * 255 + 0.5)
  end

  return string.format(
    "#%02X%02X%02X",
    channel(c.r),
    channel(c.g),
    channel(c.b)
  )
end

function M.to_rgb(color)
  local c = normalize_rgb(color)

  return {
    r = floor(c.r * 255 + 0.5),
    g = floor(c.g * 255 + 0.5),
    b = floor(c.b * 255 + 0.5),
  }
end

-- ============================================================================
-- 4. OKLab
-- Reference: Björn Ottosson's OKLab formulation.
-- ============================================================================

function M.to_oklab(color)
  local c = M.to_linear(color)

  local l = 0.4122214708 * c.r
    + 0.5363325363 * c.g
    + 0.0514459929 * c.b

  local m = 0.2119034982 * c.r
    + 0.6806995451 * c.g
    + 0.1073969566 * c.b

  local s = 0.0883024619 * c.r
    + 0.2817188376 * c.g
    + 0.6299787005 * c.b

  local l_root = l ^ (1 / 3)
  local m_root = m ^ (1 / 3)
  local s_root = s ^ (1 / 3)

  return {
    L = 0.2104542553 * l_root
      + 0.7936177850 * m_root
      - 0.0040720468 * s_root,

    a = 1.9779984951 * l_root
      - 2.4285922050 * m_root
      + 0.4505937099 * s_root,

    b = 0.0259040371 * l_root
      + 0.7827717662 * m_root
      - 0.8086757660 * s_root,
  }
end

function M.from_oklab(lab)
  assert(type(lab) == "table", "OKLab must be a table")

  assert_number(lab.L, "OKLab.L")
  assert_number(lab.a, "OKLab.a")
  assert_number(lab.b, "OKLab.b")

  local l = lab.L
    + 0.3963377774 * lab.a
    + 0.2158037573 * lab.b

  local m = lab.L
    - 0.1055613458 * lab.a
    - 0.0638541728 * lab.b

  local s = lab.L
    - 0.0894841775 * lab.a
    - 1.2914855480 * lab.b

  l = l * l * l
  m = m * m * m
  s = s * s * s

  local linear = {
    r = 4.0767416621 * l
      - 3.3077115913 * m
      + 0.2309699292 * s,

    g = -1.2684380046 * l
      + 2.6097574011 * m
      - 0.3413193965 * s,

    b = -0.0041960863 * l
      - 0.7034186147 * m
      + 1.7076147010 * s,
  }

  return M.from_linear(linear)
end

-- ============================================================================
-- 5. OKLCH
-- L = perceptual lightness
-- C = chroma
-- h = hue angle in degrees
-- ============================================================================

function M.to_oklch(color)
  local lab = M.to_oklab(color)

  local chroma = sqrt(lab.a * lab.a + lab.b * lab.b)
  local hue = 0

  if chroma > CHROMA_EPSILON then
    hue = normalize_hue(degrees(atan2(lab.b, lab.a)))
  else
    chroma = 0
  end

  return {
    L = lab.L,
    C = chroma,
    h = hue,
  }
end

-- Converts OKLCH to sRGB.
--
-- By default, out-of-gamut linear RGB channels are clipped
-- during conversion. This is not perceptual gamut mapping.
--
-- Set options.gamut_map = true to preserve lightness and hue
-- while reducing chroma to fit the sRGB gamut.
function M.from_oklch(lch, options)

  local normalized = normalize_oklch(lch)

  if options ~= nil then
    assert(type(options) == "table", "options must be a table")

    if options.gamut_map ~= nil then
      assert(
        type(options.gamut_map) == "boolean",
        "options.gamut_map must be a boolean"
      )
    end
  end

  if options and options.gamut_map then
    return M.gamut_map(normalized)
  end

  local angle = radians(normalized.h)

  return M.from_oklab({
    L = normalized.L,
    a = normalized.C * cos(angle),
    b = normalized.C * sin(angle),
  })
end

-- ============================================================================
-- 6. Gamut detection and mapping
-- ============================================================================

local function raw_oklch_to_linear(lch)
  local angle = radians(normalize_hue(lch.h))

  local lab = {
    L = lch.L,
    a = lch.C * cos(angle),
    b = lch.C * sin(angle),
  }

  local L = lab.L
  local a = lab.a
  local b = lab.b

  local l = L + 0.3963377774 * a + 0.2158037573 * b
  local m = L - 0.1055613458 * a - 0.0638541728 * b
  local s = L - 0.0894841775 * a - 1.2914855480 * b

  l = l * l * l
  m = m * m * m
  s = s * s * s

  return {
    r = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    b = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
  }
end

local function linear_in_gamut(rgb, tolerance)
  tolerance = tolerance or GAMUT_EPSILON

  return rgb.r >= -tolerance and rgb.r <= 1 + tolerance
    and rgb.g >= -tolerance and rgb.g <= 1 + tolerance
    and rgb.b >= -tolerance and rgb.b <= 1 + tolerance
end

-- Checks whether a requested OKLCH coordinate is inside sRGB gamut.
-- Unlike in_gamut(), this function accepts OKLCH coordinates directly.

function M.oklch_in_gamut(lch, tolerance)
  validate_oklch(lch)

  tolerance = tolerance or GAMUT_EPSILON
  assert_number(tolerance, "tolerance")
  assert(tolerance >= 0, "tolerance must be non-negative")

  if lch.L < 0 or lch.L > 1 or lch.C < 0 then
    return false
  end

  return linear_in_gamut(raw_oklch_to_linear(lch), tolerance)
end

-- Preserves L and h while reducing C until the color enters sRGB gamut.
function M.gamut_map(lch, iterations)
  assert(type(lch) == "table", "OKLCH must be a table")

  assert_number(lch.L, "OKLCH.L")
  assert_number(lch.C, "OKLCH.C")
  assert_number(lch.h, "OKLCH.h")

  if iterations == nil then iterations = 32 end

  assert_number(iterations, "iterations")
  assert(
    iterations >= 1 and iterations == floor(iterations),
    "iterations must be a positive integer"
  )

  local target = {
    L = clamp(lch.L, 0, 1),
    C = max(0, lch.C),
    h = normalize_hue(lch.h),
  }

  local rgb = raw_oklch_to_linear(target)

  if linear_in_gamut(rgb) then
    return M.from_linear(rgb)
  end

  -- Preserve L and hue; reduce chroma until the color enters sRGB gamut.
  local low = 0
  local high = target.C
  local best = raw_oklch_to_linear({
    L = target.L,
    C = 0,
    h = target.h,
  })

  -- Binary search for the maximum in-gamut chroma.
  for _ = 1, iterations do
    local mid = (low + high) / 2

    local candidate = raw_oklch_to_linear({
      L = target.L,
      C = mid,
      h = target.h,
    })

    if linear_in_gamut(candidate) then
      low = mid
      best = candidate
    else
      high = mid
    end
  end

  return M.from_linear(best)
end

function M.map_to_srgb(lch, iterations)
  return M.gamut_map(lch, iterations)
end

-- ============================================================================
-- 7. OKLCH transformations
-- ============================================================================

local function transformed(color, callback)
  local lch = M.to_oklch(color)

  callback(lch)

  return M.gamut_map(lch)
end

function M.lighten(color, amount)
  assert_number(amount, "amount")

  return transformed(color, function(lch)
    lch.L = clamp(lch.L + amount, 0, 1)
  end)
end

function M.darken(color, amount)
  assert_number(amount, "amount")

  return M.lighten(color, -amount)
end

function M.set_lightness(color, value)
  assert_number(value, "lightness")

  return transformed(color, function(lch)
    lch.L = clamp(value, 0, 1)
  end)
end

function M.saturate(color, amount)
  assert_number(amount, "amount")

  return transformed(color, function(lch)
    lch.C = max(0, lch.C + amount)
  end)
end

function M.desaturate(color, amount)
  assert_number(amount, "amount")

  return M.saturate(color, -amount)
end

function M.set_chroma(color, value)
  assert_number(value, "chroma")

  return transformed(color, function(lch)
    lch.C = max(0, value)
  end)
end

function M.rotate(color, angle)
  assert_number(angle, "angle")

  return transformed(color, function(lch)
    lch.h = normalize_hue(lch.h + angle)
  end)
end

function M.set_hue(color, hue)
  assert_number(hue, "hue")

  return transformed(color, function(lch)
    lch.h = normalize_hue(hue)
  end)
end

function M.transform(color, options)
  assert(type(options) == "table", "options must be a table")

  local lch = M.to_oklch(color)

  if options.L ~= nil then
    assert_number(options.L, "options.L")
    lch.L = clamp(options.L, 0, 1)
  end

  if options.C ~= nil then
    assert_number(options.C, "options.C")
    lch.C = max(0, options.C)
  end

  if options.h ~= nil then
    assert_number(options.h, "options.h")
    lch.h = normalize_hue(options.h)
  end

  if options.lightness ~= nil then
    assert_number(options.lightness, "options.lightness")
    lch.L = clamp(lch.L + options.lightness, 0, 1)
  end

  if options.chroma ~= nil then
    assert_number(options.chroma, "options.chroma")
    lch.C = max(0, lch.C + options.chroma)
  end

  if options.hue ~= nil then
    assert_number(options.hue, "options.hue")
    lch.h = normalize_hue(lch.h + options.hue)
  end

  return M.gamut_map(lch)
end

-- ============================================================================
-- 8. Mixing and alpha compositing
-- ============================================================================

local function mix_linear(a, b, amount)
  local x = M.to_linear(a)
  local y = M.to_linear(b)

  return M.from_linear({
    r = x.r + (y.r - x.r) * amount,
    g = x.g + (y.g - x.g) * amount,
    b = x.b + (y.b - x.b) * amount,
  })
end

local function mix_oklab(a, b, amount)
  local x = M.to_oklab(a)
  local y = M.to_oklab(b)

  local lab = {
    L = x.L + (y.L - x.L) * amount,
    a = x.a + (y.a - x.a) * amount,
    b = x.b + (y.b - x.b) * amount,
  }

  -- Convert without changing the public input values.
  local L = lab.L
  local C = sqrt(lab.a * lab.a + lab.b * lab.b)
  local h = normalize_hue(degrees(atan2(lab.b, lab.a)))

  return M.gamut_map({
    L = L,
    C = C,
    h = h,
  })
end

local function mix_oklch(a, b, amount)
  local x = M.to_oklch(a)
  local y = M.to_oklch(b)

  local delta = shortest_hue_delta(x.h, y.h)

  -- Hue is undefined for achromatic colors.
  if x.C < CHROMA_EPSILON then
    x.h = y.h
    delta = 0
  elseif y.C < CHROMA_EPSILON then
    y.h = x.h
    delta = 0
  end

  return M.gamut_map({
    L = x.L + (y.L - x.L) * amount,
    C = x.C + (y.C - x.C) * amount,
    h = normalize_hue(x.h + delta * amount),
  })
end

function M.mix(a, b, amount, space)
  assert_number(amount, "amount")
  assert(amount >= 0 and amount <= 1, "amount must be in [0, 1]")

  space = space or "oklab"

  assert(
    space == "linear"
      or space == "linear_rgb"
      or space == "oklab"
      or space == "oklch",
    "unsupported mixing space: " .. tostring(space)
  )

  a = normalize_rgb(a)
  b = normalize_rgb(b)

  if amount == 0 then
    return copy_rgb(a)
  elseif amount == 1 then
    return copy_rgb(b)
  end

  if space == "linear" or space == "linear_rgb" then
    return mix_linear(a, b, amount)
  elseif space == "oklab" then
    return mix_oklab(a, b, amount)
  else
    return mix_oklch(a, b, amount)
  end
end

-- Foreground over background, using linear-light compositing.
function M.blend(foreground, background, alpha)
  assert_number(alpha, "alpha")
  assert(alpha >= 0 and alpha <= 1, "alpha must be in [0, 1]")

  local fg = M.to_linear(foreground)
  local bg = M.to_linear(background)

  return M.from_linear({
    r = fg.r * alpha + bg.r * (1 - alpha),
    g = fg.g * alpha + bg.g * (1 - alpha),
    b = fg.b * alpha + bg.b * (1 - alpha),
  })
end

-- ============================================================================
-- 9. Color mathematics and measurement
-- ============================================================================

function M.luminance(color)
  local c = M.to_linear(color)

  return 0.2126 * c.r
    + 0.7152 * c.g
    + 0.0722 * c.b
end

function M.contrast(a, b)
  local l1 = M.luminance(a)
  local l2 = M.luminance(b)

  local lighter = max(l1, l2)
  local darker = min(l1, l2)

  return (lighter + 0.05) / (darker + 0.05)
end

function M.contrast_ratio(a, b)
  return M.contrast(a, b)
end

function M.distance(a, b, space)
  space = space or "oklab"

  assert(
    space == "oklab"
      or space == "rgb"
      or space == "linear"
      or space == "linear_rgb",
    "unsupported distance space: " .. tostring(space)
  )

  if space == "oklab" then
    local x = M.to_oklab(a)
    local y = M.to_oklab(b)

    local dL = x.L - y.L
    local da = x.a - y.a
    local db = x.b - y.b

    return sqrt(dL * dL + da * da + db * db)

  elseif space == "rgb" then
    local x = normalize_rgb(a)
    local y = normalize_rgb(b)

    local dr = x.r - y.r
    local dg = x.g - y.g
    local db = x.b - y.b

    return sqrt(dr * dr + dg * dg + db * db)

  elseif space == "linear" or space == "linear_rgb" then
    local x = M.to_linear(a)
    local y = M.to_linear(b)

    local dr = x.r - y.r
    local dg = x.g - y.g
    local db = x.b - y.b

    return sqrt(dr * dr + dg * dg + db * db)
  end

end

function M.delta_oklab(a, b)
  return M.distance(a, b, "oklab")
end

-- ============================================================================
-- 10. Palette utilities
-- ============================================================================

function M.nearest(color, palette, space)
  assert(type(palette) == "table", "palette must be a table")

  local best_name = nil
  local best_color = nil
  local best_distance = math.huge

  for name, candidate in pairs(palette) do
    local distance = M.distance(color, candidate, space)

    if distance < best_distance then
      best_name = name
      best_color = type(candidate) == "string"
        and candidate
        or M.copy(candidate)
      best_distance = distance
    end
  end

  if best_name == nil then
    return nil
  end

  return {
    name = best_name,
    color = best_color,
    distance = best_distance,
  }
end

-- ============================================================================
-- 11. Targeting and constraints
-- ============================================================================

function M.to_target(color, target, constraints)
  assert(type(target) == "table", "target must be a table")

  constraints = constraints or {}

  assert(
    type(constraints) == "table",
    "constraints must be a table"
  )

  local max_hue_shift = constraints.max_hue_shift
  local max_oklab_distance = constraints.max_oklab_distance
  local legacy_max_delta_e = constraints.max_delta_e

  if max_oklab_distance ~= nil and legacy_max_delta_e ~= nil then
    error(
      "use either max_oklab_distance or max_delta_e, not both"
    )
  end

  if max_oklab_distance == nil then
    max_oklab_distance = legacy_max_delta_e
  end

  if max_hue_shift ~= nil then
    assert_number(max_hue_shift, "max_hue_shift")
    assert(
      max_hue_shift >= 0 and max_hue_shift <= 180,
      "max_hue_shift must be in [0, 180]"
    )
  end

  if max_oklab_distance ~= nil then
    assert_number(max_oklab_distance, "max_oklab_distance")
    assert(
      max_oklab_distance >= 0,
      "max_oklab_distance must be non-negative"
    )
  end

  local source = M.to_oklch(color)

  local desired = {
    L = source.L,
    C = source.C,
    h = source.h,
  }

  if target.L ~= nil then desired.L = target.L end
  if target.C ~= nil then desired.C = target.C end
  if target.h ~= nil then desired.h = target.h end

  assert_number(desired.L, "target.L")
  assert_number(desired.C, "target.C")
  assert_number(desired.h, "target.h")

  desired.L = clamp(desired.L, 0, 1)
  desired.C = max(0, desired.C)
  desired.h = normalize_hue(desired.h)

  -- Hue is undefined for achromatic colors.
  local source_hue = source.h

  if source.C < CHROMA_EPSILON then
    source_hue = desired.h
  end

  -- Apply hue constraint only when source hue is meaningful.
  if max_hue_shift ~= nil
    and source.C >= CHROMA_EPSILON
  then
    local delta = shortest_hue_delta(source.h, desired.h)

    if abs(delta) > max_hue_shift then
      desired.h = normalize_hue(
        source.h
          + (delta < 0 and -max_hue_shift or max_hue_shift)
      )
    end
  end

  local result = M.gamut_map(desired)

  if max_oklab_distance ~= nil then
    local delta = M.distance(color, result, "oklab")

    if delta > max_oklab_distance then
      local low = 0
      local high = 1
      local best = normalize_rgb(color)

      local hue_start = source_hue
      local hue_delta = shortest_hue_delta(
        hue_start,
        desired.h
      )

      for _ = 1, 32 do
        local mid = (low + high) / 2

        local candidate = M.gamut_map({
          L = source.L + (desired.L - source.L) * mid,
          C = source.C + (desired.C - source.C) * mid,
          h = normalize_hue(hue_start + hue_delta * mid),
        })

        if M.distance(color, candidate, "oklab")
          <= max_oklab_distance
        then
          low = mid
          best = candidate
        else
          high = mid
        end
      end

      result = best
    end
  end

  return result
end

-- ============================================================================
-- 12. Inspection
-- ============================================================================

function M.inspect(color)
  local c = normalize_rgb(color)
  local rgb = M.to_rgb(c)
  local lab = M.to_oklab(c)
  local lch = M.to_oklch(c)

  return {
    hex = M.hex(c),

    rgb = {
      r = rgb.r,
      g = rgb.g,
      b = rgb.b,
    },

    linear = M.to_linear(c),

    oklab = {
      L = lab.L,
      a = lab.a,
      b = lab.b,
    },

    oklch = {
      L = lch.L,
      C = lch.C,
      h = lch.h,
    },

    luminance = M.luminance(c),
  }
end

-- ============================================================================
-- 13. Public helpers
-- ============================================================================

function M.copy(color)
  return copy_rgb(normalize_rgb(color))
end

-- Clamps RGB channels.
-- This function intentionally accepts a color object, not a scalar.
function M.clamp(color)
  assert(type(color) == "table", "color must be a table")

  assert_number(color.r, "color.r")
  assert_number(color.g, "color.g")
  assert_number(color.b, "color.b")

  return {
    r = clamp(color.r, 0, 1),
    g = clamp(color.g, 0, 1),
    b = clamp(color.b, 0, 1),
  }
end

function M.is_valid(color)
  if type(color) ~= "table" then
    return false
  end

  return is_finite(color.r)
    and is_finite(color.g)
    and is_finite(color.b)
    and color.r >= 0 and color.r <= 1
    and color.g >= 0 and color.g <= 1
    and color.b >= 0 and color.b <= 1
end

-- ============================================================================
-- 14. Color Optimization
--
-- Multi-resolution coordinate descent with multiple starting points.
--
-- Objective:
--   Find OKLCH coordinates whose generated sRGB HEX matches the target.
--
-- Distance:
--   Euclidean distance in OKLab.
--
-- Important:
--   This is a numerical search, not a guarantee of a globally optimal
--   continuous solution. Exact HEX matching is explicitly checked.
-- ============================================================================

local DEFAULT_OPTIMIZATION_STEPS = {
  { L = 0.01,     C = 0.01,     h = 2.0 },
  { L = 0.001,    C = 0.001,    h = 0.2 },
  { L = 0.0001,   C = 0.0001,   h = 0.02 },
  { L = 0.00001,  C = 0.00001,  h = 0.002 },
  { L = 0.000001, C = 0.000001, h = 0.0002 },
}

local function normalize_target_hex(target)
  assert(type(target) == "string", "target must be a HEX string")

  return M.hex(M.parse(target))
end

local function normalize_candidate(candidate)
  validate_oklch(candidate)

  return {
    L = clamp(candidate.L, 0, 1),
    C = max(0, candidate.C),
    h = normalize_hue(candidate.h),
  }
end

local function validate_optimization_steps(steps)
  assert(type(steps) == "table", "steps must be a table")
  assert(#steps > 0, "steps must not be empty")

  for index, step in ipairs(steps) do
    assert(type(step) == "table", "step must be a table")

    assert_number(step.L, "steps[" .. index .. "].L")
    assert_number(step.C, "steps[" .. index .. "].C")
    assert_number(step.h, "steps[" .. index .. "].h")

    assert(step.L > 0, "step.L must be positive")
    assert(step.C > 0, "step.C must be positive")
    assert(step.h > 0, "step.h must be positive")
  end
end

local function evaluate_candidate(target, candidate)
  -- Use gamut mapping before HEX serialization.
  local generated = M.hex(M.gamut_map(candidate))

  return M.distance(target, generated, "oklab"), generated
end

local function optimize_from_start(target, initial, steps, max_evaluations, target_distance)
  local current = normalize_candidate(initial)

  local best_distance, best_hex = evaluate_candidate(target, current)

  local evaluations = 1
  local iterations = 0

  if best_hex == target or best_distance <= target_distance then
    return {
      candidate = current,
      hex = best_hex,
      distance = best_distance,
      evaluations = evaluations,
      iterations = iterations,
    }
  end

  local axes = { "L", "C", "h" }

  for _, step in ipairs(steps) do
    while evaluations < max_evaluations do
      local improved = false

      local candidate_best = nil
      local candidate_distance = best_distance
      local candidate_hex = best_hex

      iterations = iterations + 1

      for _, axis in ipairs(axes) do
        for _, direction in ipairs({ -1, 1 }) do
          if evaluations >= max_evaluations then
            break
          end

          local candidate = copy_oklch(current)

          candidate[axis] = candidate[axis] + step[axis] * direction

          candidate = normalize_candidate(candidate)

          local distance, generated = evaluate_candidate(target, candidate)

          evaluations = evaluations + 1

          if generated == target then
            return {
              candidate = candidate,
              hex = generated,
              distance = 0,
              evaluations = evaluations,
              iterations = iterations,
            }
          end

          if distance + EPSILON < candidate_distance then
            candidate_best = candidate
            candidate_distance = distance
            candidate_hex = generated
            improved = true
          end
        end

        if evaluations >= max_evaluations then
          break
        end
      end

      if improved and candidate_best then
        current = candidate_best
        best_distance = candidate_distance
        best_hex = candidate_hex
      else
        break
      end

      if best_distance <= target_distance then
        break
      end
    end

    if best_hex == target or best_distance <= target_distance then
      break
    end

    if evaluations >= max_evaluations then
      break
    end
  end

  return {
    candidate = current,
    hex = best_hex,
    distance = best_distance,
    evaluations = evaluations,
    iterations = iterations,
  }
end

function M.optimize_oklch(target, opts)
  if opts == nil then
    opts = {}
  end

  assert(type(opts) == "table", "opts must be a table")

  target = normalize_target_hex(target)

  local max_evaluations = opts.max_evaluations
  if max_evaluations == nil then max_evaluations = 20000 end
  local target_distance = opts.target_distance
  if target_distance == nil then target_distance = 0 end

  assert_number(max_evaluations, "max_evaluations")
  assert(
    max_evaluations >= 1
      and max_evaluations == floor(max_evaluations),
    "max_evaluations must be a positive integer"
  )

  assert_number(target_distance, "target_distance")
  assert(target_distance >= 0, "target_distance must be non-negative")

  local steps = opts.steps
  if steps == nil then steps = DEFAULT_OPTIMIZATION_STEPS end

  validate_optimization_steps(steps)

  local target_lch = M.to_oklch(target)

  local starts = opts.starts
  if starts == nil then
    starts = {}
  end

  assert(type(starts) == "table", "starts must be a table")

  local initial = opts.initial
  if initial == nil then
    initial = target_lch
  end
  validate_oklch(initial)

  assert(
    initial.L >= 0 and initial.L <= 1,
    "initial.L must be in [0, 1]"
  )

  assert(
    initial.C >= 0,
    "initial.C must be non-negative"
  )

  local initial_starts = {
    normalize_candidate(initial),
  }

  for index, offset in ipairs(starts) do
    assert(
      type(offset) == "table",
      "starts[" .. index .. "] must be a table"
    )

    local dL = offset.L
    local dC = offset.C
    local dh = offset.h

    if dL == nil then dL = 0 end
    if dC == nil then dC = 0 end
    if dh == nil then dh = 0 end

    assert_number(dL, "starts[" .. index .. "].L")
    assert_number(dC, "starts[" .. index .. "].C")
    assert_number(dh, "starts[" .. index .. "].h")

    local candidate = {
      L = target_lch.L + dL,
      C = target_lch.C + dC,
      h = target_lch.h + dh,
    }

    initial_starts[#initial_starts + 1] =
      normalize_candidate(candidate)
  end

  local best = nil
  local total_evaluations = 0
  local total_iterations = 0
  local completed_starts = 0

  for _, start in ipairs(initial_starts) do
    if total_evaluations >= max_evaluations then
      break
    end

    local remaining = max_evaluations - total_evaluations

    local result = optimize_from_start(
      target,
      start,
      steps,
      remaining,
      target_distance
    )

    total_evaluations = total_evaluations + result.evaluations
    total_iterations = total_iterations + result.iterations
    completed_starts = completed_starts + 1

    if best == nil or result.distance < best.distance then
      best = result
    end

    if result.hex == target or result.distance <= target_distance then
      best = result
      break
    end
  end

  return {
    L = best.candidate.L,
    C = best.candidate.C,
    h = best.candidate.h,

    hex = best.hex,
    distance = best.distance,

    exact = best.hex == target,

    evaluations = total_evaluations,
    iterations = total_iterations,
    starts = completed_starts,
  }
end

-- ============================================================================
-- 15. Color Generation
-- ============================================================================

-- Generates an sRGB color from OKLCH coordinates.
--
-- Options:
--   gamut_map = true|false
--
-- Returns:
--   hex                  Generated HEX color.
--   rgb                  Generated normalized RGB.
--   oklch                Actual coordinates after conversion.
--   requested_oklch      Requested coordinates.
--   gamut_mapped         True when gamut mapping was enabled
--                        and the requested color was outside sRGB.
--   coordinates_adjusted True when actual coordinates differ
--                        from requested coordinates.

function M.generate_oklch(lch, opts)
  validate_oklch(lch)

  opts = opts or {}

  assert(type(opts) == "table", "opts must be a table")

  if opts.gamut_map ~= nil then
    assert(
      type(opts.gamut_map) == "boolean",
      "opts.gamut_map must be a boolean"
    )
  end

  -- Reject invalid OKLCH domain instead of silently normalizing it.
  assert(
    lch.L >= 0 and lch.L <= 1,
    "OKLCH.L must be in [0, 1]"
  )

  assert(
    lch.C >= 0,
    "OKLCH.C must be non-negative"
  )

  local requested = {
    L = lch.L,
    C = lch.C,
    h = normalize_hue(lch.h),
  }

  local mapped = opts.gamut_map ~= false

  local outside_gamut =
    not M.oklch_in_gamut(requested, GAMUT_EPSILON)

  local rgb

  if mapped then
    rgb = M.gamut_map(requested)
  else
    rgb = M.from_oklch(requested)
  end

  local actual = M.to_oklch(rgb)

  local coordinates_adjusted =
    abs(actual.L - requested.L) > EPSILON
    or abs(actual.C - requested.C) > EPSILON

  if requested.C > CHROMA_EPSILON
    and actual.C > CHROMA_EPSILON
  then
    coordinates_adjusted = coordinates_adjusted
      or abs(
        shortest_hue_delta(requested.h, actual.h)
      ) > 1e-5
  end

  return {
    hex = M.hex(rgb),
    rgb = M.copy(rgb),

    oklch = actual,
    requested_oklch = requested,

    gamut_mapped = mapped and outside_gamut,
    coordinates_adjusted = coordinates_adjusted,
  }
end

-- ============================================================================
-- 16. Color Variants
--
-- Generates bright, dim and muted variants from a base color.
--
-- Options:
--   bright_lightness = 0.06
--   dim_lightness = 0.06
--   bright_chroma = 1.00
--   dim_chroma = 0.90
--   muted_chroma = 0.65
-- ============================================================================

function M.variants(base, opts)
  if opts == nil then
    opts = {}
  end

  assert(type(opts) == "table", "opts must be a table")

  local source = M.to_oklch(base)

  local defaults = {
    bright = {
      lightness = 0.06,
      chroma = 1.00,
    },

    dim = {
      lightness = -0.06,
      chroma = 0.90,
    },

    muted = {
      lightness = 0.00,
      chroma = 0.65,
    },
  }

  local function resolve_variant(name)
    local config = opts[name]

    if config == nil then
      config = {}
    end

    assert(
      type(config) == "table",
      name .. " options must be a table"
    )

    local lightness = config.lightness
    local chroma = config.chroma

    if lightness == nil then
      lightness = defaults[name].lightness
    end

    if chroma == nil then
      chroma = defaults[name].chroma
    end

    assert_number(lightness, name .. ".lightness")
    assert_number(chroma, name .. ".chroma")

    assert(
      lightness >= -1 and lightness <= 1,
      name .. ".lightness must be in [-1, 1]"
    )

    assert(
      chroma >= 0,
      name .. ".chroma must be non-negative"
    )

    local requested = {
      L = clamp(source.L + lightness, 0, 1),
      C = max(0, source.C * chroma),
      h = source.h,
    }

    local generated = M.generate_oklch(requested)

    return {
      hex = generated.hex,
      rgb = generated.rgb,
      oklch = generated.oklch,
      requested_oklch = generated.requested_oklch,
      gamut_mapped = generated.gamut_mapped,
    }
  end

  return {
    base = {
      hex = M.hex(base),
      oklch = copy_oklch(source),
    },

    bright = resolve_variant("bright"),
    dim = resolve_variant("dim"),
    muted = resolve_variant("muted"),
  }
end

-- ============================================================================
-- 17. Color Harmony
--
-- Supported:
--   complementary
--   analogous
--   triadic
--   split_complementary
--   tetradic
-- ============================================================================

local HARMONY_ANGLES = {
  complementary = {
    180,
  },

  analogous = {
    -30,
    30,
  },

  triadic = {
    120,
    240,
  },

  split_complementary = {
    150,
    210,
  },

  tetradic = {
    90,
    180,
    270,
  },
}

function M.harmony(base, opts)
  if opts == nil then
    opts = {}
  end

  assert(type(opts) == "table", "opts must be a table")

  local harmony_type = opts.type
  if harmony_type == nil then harmony_type = "complementary" end

  assert(
    type(harmony_type) == "string",
    "harmony type must be a string"
  )

  local angles = HARMONY_ANGLES[harmony_type]

  assert(
    angles ~= nil,
    "unsupported harmony type: " .. tostring(harmony_type)
  )

  local source = M.to_oklch(base)
  local colors = {}

  for _, angle in ipairs(angles) do
    local generated = M.gamut_map({
      L = source.L,
      C = source.C,
      h = normalize_hue(source.h + angle),
    })

    colors[#colors + 1] = {
      angle = angle,
      color = M.hex(generated),
      oklch = M.to_oklch(generated),
    }
  end

  return {
    type = harmony_type,
    base = M.hex(base),
    colors = colors,
  }
end

-- ============================================================================
-- 18. Dynamic Palette Generation
--
-- Creates a derived palette from a base color.
--
-- Options:
--   variants = true|false
--   harmony = { type = "analogous" }
--
-- The base color is always retained.
-- ============================================================================

function M.generate_palette(base, opts)
  if opts == nil then
    opts = {}
  end

  assert(type(opts) == "table", "opts must be a table")

  local result = {
    base = M.hex(base),
  }

  if opts.variants ~= nil and opts.variants ~= false then
    local variant_options = {}

    if opts.variants == true then
      variant_options = {}
    else
      assert(
        type(opts.variants) == "table",
        "variants must be a boolean or table"
      )

      variant_options = opts.variants
    end

    result.variants = M.variants(base, variant_options)
  end

  if opts.harmony then
    assert(
      type(opts.harmony) == "table",
      "harmony must be a table"
    )

    result.harmony = M.harmony(base, opts.harmony)
  end

  return result
end

-- ============================================================================
-- 19. Module export
-- ============================================================================

return M
