local MODULE = DarkRP.Modules:Get("interface")
local UI = MODULE:Service("UI")

if UI.RNDX then return end

local band = bit.band
local bor = bit.bor
local bnot = bit.bnot
local setDrawColor = surface.SetDrawColor
local setMaterial = surface.SetMaterial
local drawTexturedRectUV = surface.DrawTexturedRectUV
local drawTexturedRect = surface.DrawTexturedRect
local copyRenderTargetToTexture = render.CopyRenderTargetToTexture
local min = math.min
local max = math.max
local DisableClipping = DisableClipping

local SHADERS_VERSION = "1744632549"
local SHADERS_GMA = [========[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]========]

local BLUR_RT_SIZE = 512
local BLUR_RT_FLAGS = bor(2, 256, 4, 8)
local BLUR_VERTICAL = "$c0_x"
local DEFAULT_SHAPE = 2.2
local DEFAULT_SPREAD = 30
local INTENSITY_SCALE = 1.2
local UV_MIN = -0.015625
local UV_MAX = 1.015625

local SHADER_TEMPLATE = [==[
screenspace_general
{
	$pixshader ""
	$vertexshader ""

	$basetexture ""
	$texture1    ""
	$texture2    ""
	$texture3    ""

	$ignorez            1
	$vertexcolor        1
	$vertextransform    1
	"<dx90"
	{
		$no_draw 1
	}

	$copyalpha                 0
	$alpha_blend_color_overlay 0
	$alpha_blend               1
	$linearwrite               1
	$linearread_basetexture    1
	$linearread_texture1       1
	$linearread_texture2       1
	$linearread_texture3       1
}
]==]

do
	local decoded = util.Base64Decode(SHADERS_GMA)

	if not decoded or #decoded == 0 then
		MODULE:Error("RNDX failed to decode its shaders")

		return
	end

	file.Write("rndx_shaders_" .. SHADERS_VERSION .. ".gma", decoded)
	game.MountGMA("data/rndx_shaders_" .. SHADERS_VERSION .. ".gma")
end

local blurRT = GetRenderTargetEx(
	"DownsampledSceneRT" .. SysTime(),
	BLUR_RT_SIZE,
	BLUR_RT_SIZE,
	RT_SIZE_LITERAL,
	MATERIAL_RT_DEPTH_SEPARATE,
	BLUR_RT_FLAGS,
	0,
	IMAGE_FORMAT_BGRA8888
)

local function getShader(name)
	return SHADERS_VERSION .. "_" .. name
end

local function clamp(value, lower, upper)
	return min(max(value, lower), upper)
end

local newFlag

do
	local flagCount = -1

	function newFlag()
		flagCount = flagCount + 1

		return 2 ^ flagCount
	end
end

local NO_TL, NO_TR, NO_BL, NO_BR = newFlag(), newFlag(), newFlag(), newFlag()
local SHAPE_CIRCLE, SHAPE_FIGMA, SHAPE_IOS = newFlag(), newFlag(), newFlag()
local BLUR = newFlag()
local MANUAL_COLOR = newFlag()
local SHAPE_MASK = SHAPE_CIRCLE + SHAPE_FIGMA + SHAPE_IOS
local DEFAULT_DRAW_FLAGS = SHAPE_FIGMA

local SHAPES = {
	[SHAPE_CIRCLE] = 2,
	[SHAPE_FIGMA] = 2.2,
	[SHAPE_IOS] = 4
}

local rndx = {}
local matrices = {}

local function createShaderMaterial(name, options)
	local keyValues = util.KeyValuesToTable(SHADER_TEMPLATE, false, true)

	for key, value in pairs(options) do
		keyValues[key] = value
	end

	local mat = CreateMaterial("rndx_shaders1" .. name .. SysTime(), "screenspace_general", keyValues)
	matrices[mat] = Matrix()

	return mat
end

local roundedMat = createShaderMaterial("rounded", {
	["$pixshader"] = getShader("rndx_rounded_ps30"),
	["$vertexshader"] = getShader("rndx_vertex_vs30")
})

local roundedTextureMat = createShaderMaterial("rounded_texture", {
	["$pixshader"] = getShader("rndx_rounded_ps30"),
	["$vertexshader"] = getShader("rndx_vertex_vs30"),
	["$basetexture"] = "loveyoumom"
})

local roundedBlurMat = createShaderMaterial("blur_horizontal", {
	["$pixshader"] = getShader("rndx_rounded_blur_ps30"),
	["$vertexshader"] = getShader("rndx_vertex_vs30"),
	["$basetexture"] = blurRT:GetName(),
	["$texture1"] = "_rt_FullFrameFB"
})

local shadowsMat = createShaderMaterial("rounded_shadows", {
	["$pixshader"] = getShader("rndx_shadows_ps30"),
	["$vertexshader"] = getShader("rndx_vertex_vs30")
})

local shadowsBlurMat = createShaderMaterial("shadows_blur_horizontal", {
	["$pixshader"] = getShader("rndx_shadows_blur_ps30"),
	["$vertexshader"] = getShader("rndx_vertex_vs30"),
	["$basetexture"] = "_rt_PowerOfTwoFB",
	["$texture1"] = "_rt_FullFrameFB"
})

local setTexture = roundedMat.SetTexture
local setMatrix = roundedMat.SetMatrix
local setFloat = roundedMat.SetFloat
local setUnpacked = Matrix().SetUnpacked

local useShadowsBlur = false
local shadowsAA = 0

local function setParams(mat, tl, tr, bl, br, w, h, power, useTexture, outlineThickness, aa)
	local matrix = matrices[mat]

	setUnpacked(
		matrix,
		bl, w, outlineThickness, 0,
		br, h, aa, 0,
		tr, power, 0, 0,
		tl, useTexture, 0, 0
	)

	setMatrix(mat, "$viewprojmat", matrix)
end

local function applyCornerParams(mat, flags, tl, tr, bl, br, w, h, useTexture, thickness, aa)
	local maxRadius = min(w, h) / 2
	local shape = SHAPES[band(flags, SHAPE_MASK)] or DEFAULT_SHAPE

	setParams(
		mat,
		band(flags, NO_TL) == 0 and clamp(tl, 0, maxRadius) or 0,
		band(flags, NO_TR) == 0 and clamp(tr, 0, maxRadius) or 0,
		band(flags, NO_BL) == 0 and clamp(bl, 0, maxRadius) or 0,
		band(flags, NO_BR) == 0 and clamp(br, 0, maxRadius) or 0,
		w,
		h,
		shape,
		useTexture,
		thickness or -1,
		aa
	)
end

local function applyColor(flags, col, fallback)
	if band(flags, MANUAL_COLOR) ~= 0 then return end

	if col then
		setDrawColor(col.r, col.g, col.b, col.a)
	else
		setDrawColor(fallback, fallback, fallback, 255)
	end
end

local function drawRounded(x, y, w, h, col, flags, tl, tr, bl, br, texture, thickness)
	if col and col.a == 0 then return end

	flags = flags or DEFAULT_DRAW_FLAGS

	if band(flags, BLUR) ~= 0 then
		rndx.DrawBlur(x, y, w, h, flags, tl, tr, bl, br, thickness)

		return
	end

	local mat = roundedMat

	if texture then
		mat = roundedTextureMat
		setTexture(mat, "$basetexture", texture)
	end

	applyCornerParams(mat, flags, tl, tr, bl, br, w, h, texture and 1 or 0, thickness, 0)
	applyColor(flags, col, 255)
	setMaterial(mat)
	drawTexturedRectUV(x, y, w, h, UV_MIN, UV_MIN, UV_MAX, UV_MAX)
end

function rndx.Draw(r, x, y, w, h, col, flags)
	drawRounded(x, y, w, h, col, flags, r, r, r, r)
end

function rndx.DrawEx(x, y, w, h, col, flags, tl, tr, bl, br)
	drawRounded(x, y, w, h, col, flags, tl, tr, bl, br)
end

function rndx.DrawOutlined(r, x, y, w, h, col, thickness, flags)
	drawRounded(x, y, w, h, col, flags, r, r, r, r, nil, thickness or 1)
end

function rndx.DrawTexture(r, x, y, w, h, col, texture, flags)
	drawRounded(x, y, w, h, col, flags, r, r, r, r, texture)
end

function rndx.DrawMaterial(r, x, y, w, h, col, mat, flags)
	local texture = mat:GetTexture("$basetexture")

	if texture then
		rndx.DrawTexture(r, x, y, w, h, col, texture, flags)
	end
end

function rndx.DrawCircle(x, y, r, col, flags)
	rndx.Draw(r / 2, x - r / 2, y - r / 2, r, r, col, (flags or 0) + SHAPE_CIRCLE)
end

function rndx.DrawCircleOutlined(x, y, r, col, thickness, flags)
	rndx.DrawOutlined(r / 2, x - r / 2, y - r / 2, r, r, col, thickness, (flags or 0) + SHAPE_CIRCLE)
end

function rndx.DrawCircleTexture(x, y, r, col, texture, flags)
	rndx.DrawTexture(r / 2, x - r / 2, y - r / 2, r, r, col, texture, (flags or 0) + SHAPE_CIRCLE)
end

function rndx.DrawCircleMaterial(x, y, r, col, mat, flags)
	rndx.DrawMaterial(r / 2, x - r / 2, y - r / 2, r, r, col, mat, (flags or 0) + SHAPE_CIRCLE)
end

function rndx.DrawBlur(x, y, w, h, flags, tl, tr, bl, br, thickness)
	flags = flags or DEFAULT_DRAW_FLAGS

	local mat = roundedBlurMat
	local aa = 0

	if useShadowsBlur then
		mat = shadowsBlurMat
		aa = shadowsAA
	end

	applyCornerParams(mat, flags, tl, tr, bl, br, w, h, 0, thickness, aa)
	setDrawColor(255, 255, 255, 255)
	setMaterial(mat)

	copyRenderTargetToTexture(blurRT)
	setFloat(mat, BLUR_VERTICAL, 0)
	drawTexturedRect(x, y, w, h)

	copyRenderTargetToTexture(blurRT)
	setFloat(mat, BLUR_VERTICAL, 1)
	drawTexturedRect(x, y, w, h)
end

function rndx.DrawShadowsEx(x, y, w, h, col, flags, tl, tr, bl, br, spread, intensity, thickness)
	if col and col.a == 0 then return end

	flags = flags or DEFAULT_DRAW_FLAGS
	spread = spread or DEFAULT_SPREAD
	intensity = intensity or spread * INTENSITY_SCALE

	local padding = spread * 2

	x = x - spread
	y = y - spread
	w = w + padding
	h = h + padding
	tl = tl + padding
	tr = tr + padding
	bl = bl + padding
	br = br + padding

	applyCornerParams(shadowsMat, flags, tl, tr, bl, br, w, h, 0, thickness, intensity)

	local oldClipping = DisableClipping(true)

	if band(flags, BLUR) ~= 0 then
		shadowsAA = intensity
		useShadowsBlur = true
		rndx.DrawBlur(x, y, w, h, flags, tl, tr, bl, br, thickness)
		useShadowsBlur = false
	end

	applyColor(flags, col, 0)
	setMaterial(shadowsMat)
	drawTexturedRectUV(x, y, w, h, UV_MIN, UV_MIN, UV_MAX, UV_MAX)

	DisableClipping(oldClipping)
end

function rndx.DrawShadows(r, x, y, w, h, col, spread, intensity, flags)
	rndx.DrawShadowsEx(x, y, w, h, col, flags, r, r, r, r, spread, intensity)
end

function rndx.SetFlag(flags, flag, enabled)
	flag = rndx[flag] or flag

	if tobool(enabled) then
		return bor(flags, flag)
	end

	return band(flags, bnot(flag))
end

rndx.NO_TL = NO_TL
rndx.NO_TR = NO_TR
rndx.NO_BL = NO_BL
rndx.NO_BR = NO_BR
rndx.SHAPE_CIRCLE = SHAPE_CIRCLE
rndx.SHAPE_FIGMA = SHAPE_FIGMA
rndx.SHAPE_IOS = SHAPE_IOS
rndx.BLUR = BLUR
rndx.MANUAL_COLOR = MANUAL_COLOR

UI.RNDX = rndx
