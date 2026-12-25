-- Library.lua

local Library = {}

Library.IconMap = {
    MapId = 135148380892747,

    IconSize = 32,
    Columns = 18,
    Rows = 18,

    Width = 18,
    Height = 18,

    Icons = {
        Accessory = 1,
        Actor = 2,
        AdGui = 3,
        AdPortal = 4,
        AirController = 5,
        AlignOrientation = 6,
        AlignPosition = 7,
        AngularVelocity = 8,
        Animation = 9,
        AnimationConstraint = 10,
        AnimationController = 11,
        AnimationFromVideoCreatorService = 12,
        Animator = 13,
        ArcHandles = 14,
        Atmosphere = 15,
        Attachment = 16,
        AudioAnalyzer = 17,
        AudioChannelMixer = 18,
        AudioChannelSplitter = 19,
        AudioChorus = 20,
        AudioCompressor = 21,
        AudioDeviceInput = 22,
        AudioDeviceOutput = 23,
        AudioDistortion = 24,
        AudioEcho = 25,
        AudioEmitter = 26,
        AudioEqualizer = 27,
        AudioFader = 28,
        AudioFilter = 29,
        AudioFlanger = 30,
        AudioGate = 31,
        AudioLimiter = 32,
        AudioListener = 33,
        AudioPitchShifter = 34,
        AudioPlayer = 35,
        AudioRecorder = 36,
        AudioReverb = 37,
        AudioTextToSpeech = 38,
        AuroraScript = 39,
        AvatarEditorService = 40,
        AvatarSettings = 41,
        Backpack = 42,
        BallSocketConstraint = 43,
        BasePlate = 44,
        Beam = 45,
        BillboardGui = 46,
        BindableEvent = 47,
        BindableFunction = 48,
        BlockMesh = 49,
        BloomEffect = 50,
        BlurEffect = 51,
        BodyAngularVelocity = 52,
        BodyColors = 53,
        BodyForce = 54,
        BodyGyro = 55,
        BodyPosition = 56,
        BodyThrust = 57,
        BodyVelocity = 58,
        Bone = 59,
        BoolValue = 60,
        BoxHandleAdornment = 61,
        Breakpoint = 62,
        BrickColorValue = 63,
        BubbleChatConfiguration = 64,
        Buggaroo = 65,
        Camera = 66,
        CanvasGroup = 67,
        CFrameValue = 68,
        ChannelTabsConfiguration = 69,
        CharacterControllerManager = 70,
        CharacterMesh = 71,
        Chat = 72,
        ChatInputBarConfiguration = 73,
        ChatWindowConfiguration = 74,
        ChorusSoundEffect = 75,
        Class = 76,
        Cleanup = 77,
        ClickDetector = 78,
        ClientReplicator = 79,
        ClimbController = 80,
        Clouds = 81,
        Color = 82,
        ColorCorrectionEffect = 83,
        CompressorSoundEffect = 84,
        ConeHandleAdornment = 85,
        Configuration = 86,
        Constant = 87,
        Constructor = 88,
        Controller = 89,
        CoreGui = 90,
        CornerWedgePart = 91,
        CylinderHandleAdornment = 92,
        CylindricalConstraint = 93,
        Decal = 94,
        DepthOfFieldEffect = 95,
        Dialog = 96,
        DialogChoice = 97,
        DistortionSoundEffect = 98,
        DragDetector = 99,
        EchoSoundEffect = 100,
        EditableImage = 101,
        EditableMesh = 102,
        Enum = 103,
        EnumMember = 104,
        EqualizerSoundEffect = 105,
        Event = 106,
        Explosion = 107,
        FaceControls = 108,
        Field = 109,
        File = 110,
        Fire = 111,
        FlangeSoundEffect = 112,
        Folder = 113,
        ForceField = 114,
        Frame = 115,
        Function = 116,
        GameSettings = 117,
        GroundController = 118,
        Handles = 119,
        HapticEffect = 120,
        HapticService = 121,
        HeightmapImporterService = 122,
        Highlight = 123,
        HingeConstraint = 124,
        Humanoid = 125,
        HumanoidDescription = 126,
        IKControl = 127,
        ImageButton = 128,
        ImageHandleAdornment = 129,
        ImageLabel = 130,
        InputAction = 131,
        InputBinding = 132,
        InputContext = 133,
        Interface = 134,
        IntersectOperation = 135,
        Keyword = 136,
        Lighting = 137,
        LinearVelocity = 138,
        LineForce = 139,
        LineHandleAdornment = 140,
        LocalFile = 141,
        LocalizationService = 142,
        LocalizationTable = 143,
        LocalScript = 144,
        MaterialService = 145,
        MaterialVariant = 146,
        MemoryStoreService = 147,
        MeshPart = 148,
        Meshparts = 149,
        MessagingService = 150,
        Method = 151,
        Model = 152,
        Modelgroups = 153,
        Module = 154,
        ModuleScript = 155,
        Motor6D = 156,
        NegateOperation = 157,
        NetworkClient = 158,
        NoCollisionConstraint = 159,
        Operator = 160,
        PackageLink = 161,
        Pants = 162,
        Part = 163,
        ParticleEmitter = 164,
        Path2D = 165,
        PathfindingLink = 166,
        PathfindingModifier = 167,
        PathfindingService = 168,
        PitchShiftSoundEffect = 169,
        Place = 170,
        Placeholder = 171,
        Plane = 172,
        PlaneConstraint = 173,
        Player = 174,
        Players = 175,
        PluginGuiService = 176,
        PointLight = 177,
        PrismaticConstraint = 178,
        Property = 179,
        ProximityPrompt = 180,
        PublishService = 181,
        Reference = 182,
        RemoteEvent = 183,
        RemoteFunction = 184,
        RenderingTest = 185,
        ReplicatedFirst = 186,
        ReplicatedScriptService = 187,
        ReplicatedStorage = 188,
        ReverbSoundEffect = 189,
        RigidConstraint = 190,
        RobloxPluginGuiService = 191,
        RocketPropulsion = 192,
        RodConstraint = 193,
        RopeConstraint = 194,
        Rotate = 195,
        ScreenGui = 196,
        Script = 197,
        ScrollingFrame = 198,
        Seat = 199,
        Selected_Workspace = 200,
        SelectionBox = 201,
        SelectionSphere = 202,
        ServerScriptService = 203,
        ServerStorage = 204,
        Service = 205,
        Shirt = 206,
        ShirtGraphic = 207,
        SkinnedMeshPart = 208,
        Sky = 209,
        Smoke = 210,
        Snap = 211,
        Snippet = 212,
        SocialService = 213,
        Sound = 214,
        SoundEffect = 215,
        SoundGroup = 216,
        SoundService = 217,
        Sparkles = 218,
        SpawnLocation = 219,
        SpecialMesh = 220,
        SphereHandleAdornment = 221,
        SpotLight = 222,
        SpringConstraint = 223,
        StandalonePluginScripts = 224,
        StarterCharacterScripts = 225,
        StarterGui = 226,
        StarterPack = 227,
        StarterPlayer = 228,
        StarterPlayerScripts = 229,
        Struct = 230,
        StyleDerive = 231,
        StyleLink = 232,
        StyleRule = 233,
        StyleSheet = 234,
        SunRaysEffect = 235,
        SurfaceAppearance = 236,
        SurfaceGui = 237,
        SurfaceLight = 238,
        SurfaceSelection = 239,
        SwimController = 240,
        TaskScheduler = 241,
        Team = 242,
        Teams = 243,
        Terrain = 244,
        TerrainDetail = 245,
        TestService = 246,
        TextBox = 247,
        TextBoxService = 248,
        TextButton = 249,
        TextChannel = 250,
        TextChatCommand = 251,
        TextChatService = 252,
        TextLabel = 253,
        TextString = 254,
        Texture = 255,
        Tool = 256,
        Torque = 257,
        TorsionSpringConstraint = 258,
        Trail = 259,
        TremoloSoundEffect = 260,
        TrussPart = 261,
        TypeParameter = 262,
        UGCValidationService = 263,
        UIAspectRatioConstraint = 264,
        UICorner = 265,
        UIDragDetector = 266,
        UIFlexItem = 267,
        UIGradient = 268,
        UIGridLayout = 269,
        UIListLayout = 270,
        UIPadding = 271,
        UIPageLayout = 272,
        UIScale = 273,
        UISizeConstraint = 274,
        UIStroke = 275,
        UITableLayout = 276,
        UITextSizeConstraint = 277,
        UnionOperation = 278,
        Unit = 279,
        UniversalConstraint = 280,
        UnreliableRemoteEvent = 281,
        UpdateAvailable = 282,
        UserService = 283,
        Value = 284,
        Variable = 285,
        VectorForce = 286,
        VehicleSeat = 287,
        VideoDisplay = 288,
        VideoFrame = 289,
        VideoPlayer = 290,
        ViewportFrame = 291,
        VirtualUser = 292,
        VoiceChannel = 293,
        Voicechat = 294,
        VoiceChatService = 295,
        VRService = 296,
        WedgePart = 297,
        Weld = 298,
        WeldConstraint = 299,
        Wire = 300,
        WireframeHandleAdornment = 301,
        Workspace = 302,
        WorldModel = 303,
        WrapDeformer = 304,
        WrapLayer = 305,
        WrapTarget = 306,
        
        Color3Value = 284,
        IntValue = 284,
        NumberValue = 284,
        ObjectValue = 284,
        RayValue = 284,
        StringValue = 284,
        Vector3Value = 284,
    }
}

Library.MiscIconMap = {
	MapId = 6511490623,

	IconSize = 16,
	Columns = 16,
	Rows = 16,

	Icons = {
		Reference = 1,
		Cut = 2,
		Cut_Disabled = 3,
		Copy = 4,
		Copy_Disabled = 5,
		Paste = 6,
		Paste_Disabled = 7,
		Delete = 8,
		Delete_Disabled = 9,
		Group = 10,
		Group_Disabled = 11,
		Ungroup = 12,
		Ungroup_Disabled = 13,
		TeleportTo = 14,
		Rename = 15,
		JumpToParent = 16,
		ExploreData = 17,
		Save = 18,
		CallFunction = 19,
		CallRemote = 20,
		Undo = 21,
		Undo_Disabled = 22,
		Redo = 23,
		Redo_Disabled = 24,

		Expand_Over = 25,
		Expand = 26,
		Collapse_Over = 27,
		Collapse = 28,

		SelectChildren = 29,
		SelectChildren_Disabled = 30,
		InsertObject = 31,
		ViewScript = 32,
		AddStar = 33,
		RemoveStar = 34,
		Script_Disabled = 35,
		LocalScript_Disabled = 36,
		Play = 37,
		Pause = 38,
		Rename_Disabled = 39,

		Empty = 1001,
	}
}

function Library:GetIcon(iconName, mapName)
    local map = self[mapName or "IconMap"]

    local index = map.Icons[iconName] or map.Icons.Class
    index -= 1

    local column = index % map.Columns
    local row = math.floor(index / map.Columns)

    return {
        Image = "rbxassetid://" .. map.MapId,
        ImageRectOffset = Vector2.new(column * map.IconSize, row * map.IconSize),
        ImageRectSize = Vector2.new(map.IconSize, map.IconSize)
    }
end

function Library:SetIcon(imageLabel, iconName, mapName)
    local icon = self:GetIcon(iconName, mapName)

    imageLabel.Image = icon.Image
    imageLabel.ImageRectOffset = icon.ImageRectOffset
    imageLabel.ImageRectSize = icon.ImageRectSize
    imageLabel.ScaleType = Enum.ScaleType.Crop
end

-- Ui

local Colors = {
    Background = Color3.fromRGB(12, 12, 14),
    Header = Color3.fromRGB(18, 12, 14),
    Sidebar = Color3.fromRGB(16, 10, 12),
    Outline = Color3.fromRGB(85, 15, 24),

    Text = Color3.fromRGB(210, 210, 210),
    SubText = Color3.fromRGB(155, 135, 139),

    Accent = Color3.fromRGB(120, 12, 28),
    AccentDark = Color3.fromRGB(65, 8, 16),
    Hover = Color3.fromRGB(38, 15, 19),
    Active = Color3.fromRGB(90, 12, 25),
}

local DefaultColors = table.freeze(table.clone(Colors))

local T = setmetatable({}, {

    __index = function(_, key)

        assert(Colors[key], "Unknown theme color: " .. tostring(key))

        return { ThemeKey = key }

    end

})

local function create(class, properties, parent)

    local instance = Instance.new(class)

    for prop, value in properties or {} do

        if prop == "Parent" then
            continue
        end

        if type(value) == "table" and value.ThemeKey then

            instance:SetAttribute("Theme_" .. prop, value.ThemeKey)

            value = Colors[value.ThemeKey]

        end

        instance[prop] = value

    end

    instance.Parent = parent or (properties and properties.Parent)

    return instance

end

local function corner(parent, radius)

    return create("UICorner", { CornerRadius = UDim.new(0, radius or 2) }, parent)

end

local function stroke(parent, color, thickness)

    return create("UIStroke", { Color = color or T.Outline, Thickness = thickness or 1 }, parent)

end

local function padding(parent, bottom, left, right, top)

    return create("UIPadding", {
        PaddingBottom = UDim.new(0, bottom or 0),
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0)
    }, parent)

end

local function layout(parent, spacing, direction, horizontalAlignment, verticalAlignment)

    return create("UIListLayout", {
        Padding = UDim.new(0, spacing or 0),
        FillDirection = direction or Enum.FillDirection.Vertical,
        HorizontalAlignment = horizontalAlignment or Enum.HorizontalAlignment.Left,
        VerticalAlignment = verticalAlignment or Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder
    }, parent)

end

local function darken(color, amount)

    amount = amount or 10

    return Color3.fromRGB(
        math.clamp(math.round(color.R * 255) - amount, 0, 255),
        math.clamp(math.round(color.G * 255) - amount, 0, 255),
        math.clamp(math.round(color.B * 255) - amount, 0, 255)
    )

end

local ui = {
    Colors = Colors,
    DefaultColors = DefaultColors,
    Theme = T,
    Templates = {},

    Create = create,
    Corner = corner,
    Stroke = stroke,
    Padding = padding,
    Layout = layout,
    Darken = darken
}

ui.ScreenGui = create("ScreenGui", {
    Name = "DevKit",
    ResetOnSpawn = false
}, game.CoreGui)

function ui.ApplyTheme(colors)

    assert(type(colors) == "table", "colors must be a table")

    for key, color in colors do

        if Colors[key] ~= nil and typeof(color) == "Color3" then

            Colors[key] = color

        end

    end

    for _, instance in ui.ScreenGui:GetDescendants() do

        for attribute, key in instance:GetAttributes() do

            local prop = attribute:match("^Theme_(.+)$")

            if prop and Colors[key] then

                instance[prop] = Colors[key]

            end

        end

    end

end

function ui.ResetTheme()

    ui.ApplyTheme(DefaultColors)

end

Library.Ui = ui

return Library
