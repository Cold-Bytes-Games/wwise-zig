const builtin = @import("builtin");
const c = @import("wwise_c");
const constants = @import("constants.zig");
const enums = @import("enums.zig");
const sound_engine_types = @import("sound_engine_types.zig");
const speaker_config = @import("speaker_config.zig");
const std = @import("std");
const typedefs = @import("typedefs.zig");
const wwise_options = @import("wwise_options");
const zig = @import("zig.zig");

pub const AkJobWorkerFunc = ?*const fn (in_job_type: typedefs.AkJobType, in_execution_time_usec: u32) callconv(.c) void;

pub const AkJobMgrSettings = extern struct {
    fn_request_job_worker: FuncRequestJobWorker = null,
    max_active_workers: [constants.AK_NUM_JOB_TYPES]u32 = @splat(0),
    num_memory_slabs: u32 = 0,
    memory_slab_size: u32 = 0,
    p_client_data: ?*anyopaque = null,

    pub const FuncRequestJobWorker = c.WWISEC_AkJobMgrSettings_FuncRequestJobWorker;

    pub inline fn fromC(value: c.WWISEC_AkJobMgrSettings) AkJobMgrSettings {
        return zig.reinterpretCast(AkJobMgrSettings, value);
    }

    pub inline fn toC(self: AkJobMgrSettings) c.WWISEC_AkJobMgrSettings {
        return zig.reinterpretCast(c.WWISEC_AkJobMgrSettings, self);
    }

    comptime {
        std.debug.assert(@sizeOf(AkJobMgrSettings) == @sizeOf(c.WWISEC_AkJobMgrSettings));
    }
};

pub const AkFloorPlane = enum(zig.DefaultEnumType) {
    xz = c.WWISEC_AkFloorPlane_XZ,
    xy = c.WWISEC_AkFloorPlane_XY,
    yz = c.WWISEC_AkFloorPlane_YZ,

    pub const Default = AkFloorPlane.xz;
};

pub const AkAssertHook = ?*const fn (in_expression: ?[*:0]const u8, in_filename: ?[*:0]const u8, in_line_number: i32) callconv(.c) void;
pub const AkBackgroundMusicChangeCallbackFunc = ?*const fn (in_background_music_muted: bool, in_cookie: ?*anyopaque) callconv(.c) enums.AKRESULT;
pub const AkProfilerPushTimerFunc = ?*const fn (in_plugin_id: typedefs.AkPluginID, in_zone_name: ?[*:0]const u8) callconv(.c) void;
pub const AkProfilerPopTimerFunc = ?*const fn () callconv(.c) void;
pub const AkProfilerPostMarkerFunc = ?*const fn (in_plugin_id: typedefs.AkPluginID, in_marker_name: ?[*:0]const u8) callconv(.c) void;

pub const AkInitSettings = struct {
    pfn_assert_hook: AkAssertHook = null,
    max_num_paths: u32 = 0,
    command_queue_size: u32 = 0,
    enable_game_sync_preparation: bool = false,
    continuous_playback_look_ahead: u32 = 0,
    streaming_look_ahead_ratio: f32 = 0.0,
    num_samples_per_frame: u32 = 0,
    monitor_queue_pool_size: u32 = 0,
    cpu_monitor_queue_max_size: u32 = 0,
    settings_main_output: sound_engine_types.AkOutputSettings = .{},
    settings_job_manager: AkJobMgrSettings = .{},
    max_hardware_timeout_ms: u32 = 0,
    use_sound_bank_mgr_thread: bool = false,
    use_lengine_thread: bool = false,
    bgm_callback: AkBackgroundMusicChangeCallbackFunc = null,
    bgm_callback_cookie: ?*anyopaque = null,
    plugin_dll_path: ?[]const u8 = "",
    floor_plane: AkFloorPlane = .xz,
    game_units_to_meters: f32 = 0.0,
    bank_read_buffer_size: u32 = 0,
    debug_out_of_range_limit: f32 = 0.0,
    debug_out_of_range_check_enabled: bool = false,
    offline_rendering: bool = false,
    fn_profiler_push_timer: AkProfilerPushTimerFunc = null,
    fn_profiler_pop_timer: AkProfilerPopTimerFunc = null,
    fn_profiler_post_marker: AkProfilerPostMarkerFunc = null,

    pub fn deinit(self: AkInitSettings, allocator: std.mem.Allocator) void {
        if (self.plugin_dll_path) |plugin_dll_path| {
            allocator.free(plugin_dll_path);
        }
    }

    pub fn fromC(allocator: std.mem.Allocator, value: c.WWISEC_AkInitSettings) !AkInitSettings {
        return .{
            .pfn_assert_hook = value.pfnAssertHook,
            .max_num_paths = value.uMaxNumPaths,
            .command_queue_size = value.uCommandQueueSize,
            .enable_game_sync_preparation = value.bEnableGameSyncPreparation,
            .continuous_playback_look_ahead = value.uContinuousPlaybackLookAhead,
            .streaming_look_ahead_ratio = value.fStreamingLookAheadRatio,
            .num_samples_per_frame = value.uNumSamplesPerFrame,
            .monitor_queue_pool_size = value.uMonitorQueuePoolSize,
            .cpu_monitor_queue_max_size = value.uCpuMonitorQueueMaxSize,
            .settings_main_output = sound_engine_types.AkOutputSettings.fromC(value.settingsMainOutput),
            .settings_job_manager = AkJobMgrSettings.fromC(value.settingsJobManager),
            .max_hardware_timeout_ms = value.uMaxHardwareTimeoutMs,
            .use_sound_bank_mgr_thread = value.bUseSoundBankMgrThread,
            .use_lengine_thread = value.bUseLEngineThread,
            .bgm_callback = @ptrCast(value.BGMCallback),
            .bgm_callback_cookie = value.BGMCallbackCookie,
            .plugin_dll_path = if (value.szPluginDLLPath != null) try zig.fromOSChar(allocator, value.szPluginDLLPath) else null,
            .floor_plane = @fromBackingInt(@intCast(value.eFloorPlane)),
            .game_units_to_meters = value.fGameUnitsToMeters,
            .bank_read_buffer_size = value.uBankReadBufferSize,
            .debug_out_of_range_limit = value.fDebugOutOfRangeLimit,
            .debug_out_of_range_check_enabled = value.bDebugOutOfRangeCheckEnabled,
            .offline_rendering = value.bOfflineRendering,
            .fn_profiler_push_timer = value.fnProfilerPushTimer,
            .fn_profiler_pop_timer = @ptrCast(value.fnProfilerPopTimer),
            .fn_profiler_post_marker = value.fnProfilerPostMarker,
        };
    }

    pub fn toC(self: AkInitSettings, allocator: std.mem.Allocator) !c.WWISEC_AkInitSettings {
        return .{
            .pfnAssertHook = self.pfn_assert_hook,
            .uMaxNumPaths = self.max_num_paths,
            .uCommandQueueSize = self.command_queue_size,
            .bEnableGameSyncPreparation = self.enable_game_sync_preparation,
            .uContinuousPlaybackLookAhead = self.continuous_playback_look_ahead,
            .uNumSamplesPerFrame = self.num_samples_per_frame,
            .fStreamingLookAheadRatio = self.streaming_look_ahead_ratio,
            .uMonitorQueuePoolSize = self.monitor_queue_pool_size,
            .uCpuMonitorQueueMaxSize = self.cpu_monitor_queue_max_size,
            .settingsMainOutput = self.settings_main_output.toC(),
            .settingsJobManager = self.settings_job_manager.toC(),
            .uMaxHardwareTimeoutMs = self.max_hardware_timeout_ms,
            .bUseSoundBankMgrThread = self.use_sound_bank_mgr_thread,
            .bUseLEngineThread = self.use_lengine_thread,
            .BGMCallback = @ptrCast(self.bgm_callback),
            .BGMCallbackCookie = self.bgm_callback_cookie,
            .szPluginDLLPath = if (self.plugin_dll_path != null) @ptrCast(try zig.toOSChar(allocator, self.plugin_dll_path.?)) else null,
            .eFloorPlane = @backingInt(self.floor_plane),
            .fGameUnitsToMeters = self.game_units_to_meters,
            .uBankReadBufferSize = self.bank_read_buffer_size,
            .fDebugOutOfRangeLimit = self.debug_out_of_range_limit,
            .bDebugOutOfRangeCheckEnabled = self.debug_out_of_range_check_enabled,
            .bOfflineRendering = self.offline_rendering,
            .fnProfilerPushTimer = self.fn_profiler_push_timer,
            .fnProfilerPopTimer = @ptrCast(self.fn_profiler_pop_timer),
            .fnProfilerPostMarker = self.fn_profiler_post_marker,
        };
    }
};

pub const AkThreadProperties = blk: {
    switch (builtin.os.tag) {
        .windows => {
            break :blk WIN_AkThreadProperties;
        },
        .linux, .ios, .macos => {
            break :blk POSIX_AkThreadProperties;
        },
        else => {
            @compileError("Implement AkThreadProperties for the platform");
        },
    }
};

pub const WIN_AkThreadProperties = extern struct {
    priority: i32 = 0,
    affinity_mask: u32 = 0,
    stack_size: u32 = 0,

    pub inline fn fromC(value: c.WWISEC_WIN_AkThreadProperties) WIN_AkThreadProperties {
        return zig.reinterpretCast(WIN_AkThreadProperties, value);
    }

    pub inline fn toC(self: WIN_AkThreadProperties) c.WWISEC_WIN_AkThreadProperties {
        return zig.reinterpretCast(c.WWISEC_WIN_AkThreadProperties, self);
    }

    comptime {
        std.debug.assert(@sizeOf(WIN_AkThreadProperties) == @sizeOf(c.WWISEC_WIN_AkThreadProperties));
    }
};

pub const POSIX_AkThreadProperties = extern struct {
    priority: i32 = 0,
    stack_size: usize = 0,
    sched_policy: i32 = 0,
    affinity_mask: u32 = 0,

    pub inline fn fromC(value: c.WWISEC_POSIX_AkThreadProperties) POSIX_AkThreadProperties {
        return zig.reinterpretCast(POSIX_AkThreadProperties, value);
    }

    pub inline fn toC(self: POSIX_AkThreadProperties) c.WWISEC_POSIX_AkThreadProperties {
        return zig.reinterpretCast(c.WWISEC_POSIX_AkThreadProperties, self);
    }

    comptime {
        std.debug.assert(@sizeOf(POSIX_AkThreadProperties) == @sizeOf(c.WWISEC_POSIX_AkThreadProperties));
    }
};

pub const AkPlatformInitSettings = switch (wwise_options.platform) {
    .windows => WIN_AkPlatformInitSettings,
    .android => ANDROID_AkPlatformInitSettings,
    .linux => LINUX_AkPlatformInitSettings,
    .macos => MACOSX_AkPlatformInitSettings,
    .ios => IOS_AkPlatformInitSettings,
    else => @compileError("Implement AkPlatformInitSettings for the platform"),
};

pub const WIN_AkPlatformInitSettings = extern struct {
    thread_l_engine: WIN_AkThreadProperties = .{},
    thread_output_mgr: WIN_AkThreadProperties = .{},
    thread_bank_manager: WIN_AkThreadProperties = .{},
    thread_monitor: WIN_AkThreadProperties = .{},
    num_refills_in_voice: u16 = 0,
    sample_rate: u32 = 0,
    enable_avx_support: bool = false,
    max_system_audio_objects: u32 = 0,

    pub inline fn fromC(value: c.WWISEC_WIN_AkPlatformInitSettings) WIN_AkPlatformInitSettings {
        return zig.reinterpretCast(WIN_AkPlatformInitSettings, value);
    }

    pub inline fn toC(self: WIN_AkPlatformInitSettings) c.WWISEC_WIN_AkPlatformInitSettings {
        return zig.reinterpretCast(c.WWISEC_WIN_AkPlatformInitSettings, self);
    }

    comptime {
        std.debug.assert(@sizeOf(WIN_AkPlatformInitSettings) == @sizeOf(c.WWISEC_WIN_AkPlatformInitSettings));
    }
};

pub const AkAudioAPILinux = packed struct(zig.DefaultEnumType) {
    pulse_audio: bool = false,
    alsa: bool = false,
    padding: u30 = 0,

    pub const Default: AkAudioAPILinux = .{ .pulse_audio = true, .alsa = true };

    pub fn fromC(value: c.WWISEC_AkAudioAPILinux) AkAudioAPILinux {
        return @bitCast(value);
    }

    pub fn toC(self: AkAudioAPILinux) c.WWISEC_AkAudioAPILinux {
        return @bitCast(self);
    }
};

pub const LINUX_AkPlatformInitSettings = extern struct {
    thread_l_engine: POSIX_AkThreadProperties = .{},
    thread_output_mgr: POSIX_AkThreadProperties = .{},
    thread_bank_manager: POSIX_AkThreadProperties = .{},
    thread_monitor: POSIX_AkThreadProperties = .{},
    sample_rate: u32 = 0,
    num_refills_in_voice: u16 = 0,
    audio_api: AkAudioAPILinux = AkAudioAPILinux.Default,
    sample_type: typedefs.AkDataTypeID = 0,

    pub inline fn fromC(value: c.WWISEC_LINUX_AkPlatformInitSettings) LINUX_AkPlatformInitSettings {
        return zig.reinterpretCast(LINUX_AkPlatformInitSettings, value);
    }

    pub inline fn toC(self: LINUX_AkPlatformInitSettings) c.WWISEC_LINUX_AkPlatformInitSettings {
        return zig.reinterpretCast(c.WWISEC_LINUX_AkPlatformInitSettings, self);
    }

    comptime {
        std.debug.assert(@sizeOf(LINUX_AkPlatformInitSettings) == @sizeOf(c.WWISEC_LINUX_AkPlatformInitSettings));
    }
};

pub const AkAudioAPIMac = packed struct(zig.DefaultEnumType) {
    av_audio_engine: bool = false,
    audio_unit: bool = false,
    padding: u30 = 0,

    pub const Default: AkAudioAPIMac = .{ .av_audio_engine = true, .audio_unit = true };

    pub fn fromC(value: c.WWISEC_AkAudioAPIMac) AkAudioAPIMac {
        return @bitCast(value);
    }

    pub fn toC(self: AkAudioAPIMac) c.WWISEC_AkAudioAPIMac {
        return @bitCast(self);
    }
};

pub const MACOSX_AkPlatformInitSettings = extern struct {
    thread_l_engine: POSIX_AkThreadProperties = .{},
    thread_output_mgr: POSIX_AkThreadProperties = .{},
    thread_bank_manager: POSIX_AkThreadProperties = .{},
    thread_monitor: POSIX_AkThreadProperties = .{},

    sample_rate: u32 = 0,
    num_refills_in_voice: u16 = 0,

    audio_api: AkAudioAPIMac = AkAudioAPIMac.Default,
    num_spatial_audio_point_sources: u32 = 0,
    verbose_system_output: bool = false,

    pub inline fn fromC(value: c.WWISEC_MACOSX_AkPlatformInitSettings) MACOSX_AkPlatformInitSettings {
        return zig.reinterpretCast(MACOSX_AkPlatformInitSettings, value);
    }

    pub inline fn toC(self: MACOSX_AkPlatformInitSettings) c.WWISEC_MACOSX_AkPlatformInitSettings {
        return zig.reinterpretCast(c.WWISEC_MACOSX_AkPlatformInitSettings, self);
    }

    comptime {
        std.debug.assert(@sizeOf(MACOSX_AkPlatformInitSettings) == @sizeOf(c.WWISEC_MACOSX_AkPlatformInitSettings));
    }
};

pub const IOS_AkAudioSessionCategory = enum(zig.DefaultEnumType) {
    ambient = c.WWISEC_IOS_AkAudioSessionCategoryAmbient,
    solo_ambient = c.WWISEC_IOS_AkAudioSessionCategorySoloAmbient,
    play_and_record = c.WWISEC_IOS_AkAudioSessionCategoryPlayAndRecord,
    playback = c.WWISEC_IOS_AkAudioSessionCategoryPlayback,
};

pub const IOS_AkAudioSessionCategoryOptions = enum(zig.DefaultEnumType) {
    mix_with_others = c.WWISEC_IOS_AkAudioSessionCategoryOptionMixWithOthers,
    duck_others = c.WWISEC_IOS_AkAudioSessionCategoryOptionDuckOthers,
    allow_bluetooth = c.WWISEC_IOS_AkAudioSessionCategoryOptionAllowBluetooth,
    default_to_speaker = c.WWISEC_IOS_AkAudioSessionCategoryOptionDefaultToSpeaker,
    allow_bluetooth_a2dp = c.WWISEC_IOS_AkAudioSessionCategoryOptionAllowBluetoothA2DP,
};

pub const IOS_AkAudioSessionMode = enum(zig.DefaultEnumType) {
    default = c.WWISEC_IOS_AkAudioSessionModeDefault,
    voice_chat = c.WWISEC_IOS_AkAudioSessionModeVoiceChat,
    game_chat = c.WWISEC_IOS_AkAudioSessionModeGameChat,
    video_recording = c.WWISEC_IOS_AkAudioSessionModeVideoRecording,
    measurement = c.WWISEC_IOS_AkAudioSessionModeMeasurement,
    movie_playback = c.WWISEC_IOS_AkAudioSessionModeMoviePlayback,
    video_chat = c.WWISEC_IOS_AkAudioSessionModeVideoChat,
};

pub const IOS_AkAudioSessionRouteSharingPolicy = enum(zig.DefaultEnumType) {
    default = c.WWISEC_IOS_AkAudioSessionRouteSharingPolicyDefault,
    long_form_audio = c.WWISEC_IOS_AkAudioSessionRouteSharingPolicyLongFormAudio,
    long_form_video = c.WWISEC_IOS_AkAudioSessionRouteSharingPolicyLongFormVideo,
};

pub const IOS_AkAudioSessionSetActiveOptions = enum(zig.DefaultEnumType) {
    notify_others_on_deactivation = c.WWISEC_IOS_AkAudioSessionSetActiveOptionNotifyOthersOnDeactivation,
};

pub const IOS_AkAudioSessionBehaviorOptions = enum(zig.DefaultEnumType) {
    suspend_in_background = c.WWISEC_IOS_AkAudioSessionBehaviorSuspendInBackground,
};

pub const IOS_AkAudioSessionProperties = extern struct {
    category: IOS_AkAudioSessionCategory = .ambient,
    category_options: IOS_AkAudioSessionCategoryOptions = .mix_with_others,
    mode: IOS_AkAudioSessionMode = .default,
    route_sharing_policy: IOS_AkAudioSessionRouteSharingPolicy = .default,
    set_activate_options: IOS_AkAudioSessionSetActiveOptions = .notify_others_on_deactivation,
    audio_session_behavior: IOS_AkAudioSessionBehaviorOptions = .suspend_in_background,

    pub inline fn fromC(value: c.WWISEC_IOS_AkAudioSessionProperties) IOS_AkAudioSessionProperties {
        return zig.reinterpretCast(IOS_AkAudioSessionProperties, value);
    }

    pub inline fn toC(self: IOS_AkAudioSessionProperties) c.WWISEC_IOS_AkAudioSessionProperties {
        return zig.reinterpretCast(c.WWISEC_IOS_AkAudioSessionProperties, self);
    }

    comptime {
        std.debug.assert(@sizeOf(IOS_AkAudioSessionProperties) == @sizeOf(c.WWISEC_IOS_AkAudioSessionProperties));
    }
};

pub const AkAudioAPIiOs = packed struct(zig.DefaultEnumType) {
    av_audio_engine: bool = false,
    audio_unit: bool = false,
    padding: u30 = 0,

    pub const Default: AkAudioAPIiOs = .{ .av_audio_engine = true, .audio_unit = true };

    pub fn fromC(value: c.WWISEC_AkAudioAPIiOS) AkAudioAPIiOs {
        return @bitCast(value);
    }

    pub fn toC(self: AkAudioAPIiOs) c.WWISEC_AkAudioAPIiOS {
        return @bitCast(self);
    }
};

pub const AKMOTION_RESIDENT_MODE = c.WWISEC_AKMOTION_RESIDENT_MODE;

pub const IOS_AudioInputCallbackFunc = c.WWISEC_IOS_AudioInputCallbackFunc;
pub const IOS_AudioInterruptionCallbackFunc = c.WWISEC_IOS_AudioInterruptionCallbackFunc;

pub const IOS_AkAudioCallbacks = extern struct {
    input_callback: IOS_AudioInputCallbackFunc = null,
    input_callback_cookie: ?*anyopaque = null,
    interruption_callback: IOS_AudioInterruptionCallbackFunc = null,
    interruption_callback_cookie: ?*anyopaque = null,

    pub inline fn fromC(value: c.WWISEC_IOS_AkAudioCallbacks) IOS_AkAudioCallbacks {
        return zig.reinterpretCast(IOS_AkAudioCallbacks, value);
    }

    pub inline fn toC(self: IOS_AkAudioCallbacks) c.WWISEC_IOS_AkAudioCallbacks {
        return zig.reinterpretCast(c.WWISEC_IOS_AkAudioCallbacks, self);
    }

    comptime {
        std.debug.assert(@sizeOf(IOS_AkAudioCallbacks) == @sizeOf(c.WWISEC_IOS_AkAudioCallbacks));
    }
};

pub const IOS_AkPlatformInitSettings = extern struct {
    thread_l_engine: POSIX_AkThreadProperties = .{},
    thread_output_mgr: POSIX_AkThreadProperties = .{},
    thread_bank_manager: POSIX_AkThreadProperties = .{},
    thread_monitor: POSIX_AkThreadProperties = .{},
    sample_rate: u32 = 0,
    num_refills_in_voice: u16 = 0,
    audio_session: IOS_AkAudioSessionProperties = .{},
    audio_callbacks: IOS_AkAudioCallbacks = .{},
    audio_api: AkAudioAPIiOs = AkAudioAPIiOs.Default,
    num_spatial_audio_point_sources: u32 = 0,
    verbose_system_output: bool = false,

    pub inline fn fromC(value: c.WWISEC_IOS_AkPlatformInitSettings) IOS_AkPlatformInitSettings {
        return zig.reinterpretCast(IOS_AkPlatformInitSettings, value);
    }

    pub inline fn toC(self: IOS_AkPlatformInitSettings) c.WWISEC_IOS_AkPlatformInitSettings {
        return zig.reinterpretCast(c.WWISEC_IOS_AkPlatformInitSettings, self);
    }

    comptime {
        std.debug.assert(@sizeOf(IOS_AkPlatformInitSettings) == @sizeOf(c.WWISEC_IOS_AkPlatformInitSettings));
    }
};

pub const AkAudioAPIAndroid = packed struct(zig.DefaultEnumType) {
    aaudio: bool = false,
    opensl_es: bool = false,
    pad0: u6 = 0,
    dolby_atmos: bool = false,
    android_spatializer: bool = false,
    pad1: u22 = 0,

    pub const Default: AkAudioAPIAndroid = .{ .aaudio = true, .opensl_es = true, .dolby_atmos = true, .android_spatializer = true };

    pub inline fn fromC(value: c.WWISEC_AkAudioAPIAndroid) AkAudioAPIAndroid {
        return @bitCast(value);
    }

    pub inline fn toC(self: AkAudioAPIAndroid) c.WWISEC_AkAudioAPIAndroid {
        return @bitCast(self);
    }
};

pub const Android_AkAudioPath = enum(zig.DefaultEnumType) {
    legacy = c.WWISEC_Android_AkAudioPath_AkAudioPath_Legacy,
    low_latency = c.WWISEC_Android_AkAudioPath_AkAudioPath_LowLatency,
    exclusive = c.WWISEC_Android_AkAudioPath_AkAudioPath_Exclusive,

    pub const default: Android_AkAudioPath = @fromBackingInt(@intCast(c.WWISEC_Android_AkAudioPath_AkAudioPath_Default));
};

pub const ANDROID_AkPlatformInitSettings = extern struct {
    thread_l_engine: POSIX_AkThreadProperties = .{},
    thread_output_mgr: POSIX_AkThreadProperties = .{},
    thread_bank_manager: POSIX_AkThreadProperties = .{},
    thread_monitor: POSIX_AkThreadProperties = .{},
    audio_api: AkAudioAPIAndroid = AkAudioAPIAndroid.Default,
    audio_path: Android_AkAudioPath = .default,
    sample_rate: u32 = 0,
    num_refills_in_voice: u16 = 0,
    p_sl_engine: ?*anyopaque = null,
    p_java_vm: ?*anyopaque = null,
    j_activity: ?*anyopaque = null,
    verbose_sink: bool = false,

    pub inline fn fromC(value: c.WWISEC_ANDROID_AkPlatformInitSettings) ANDROID_AkPlatformInitSettings {
        return zig.reinterpretCast(ANDROID_AkPlatformInitSettings, value);
    }

    pub inline fn toC(self: ANDROID_AkPlatformInitSettings) c.WWISEC_ANDROID_AkPlatformInitSettings {
        return zig.reinterpretCast(c.WWISEC_ANDROID_AkPlatformInitSettings, self);
    }

    comptime {
        std.debug.assert(@sizeOf(ANDROID_AkPlatformInitSettings) == @sizeOf(c.WWISEC_ANDROID_AkPlatformInitSettings));
    }
};

comptime {
    @setEvalBranchQuota(5000);
    @import("std").testing.refAllDecls(@This());

    zig.refWwiseMarshalling(@This());
}
