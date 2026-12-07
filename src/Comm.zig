const c = @import("wwise_c");
const std = @import("std");
const zig = @import("zig.zig");

pub const AK_COMM_DEFAULT_DISCOVERY_PORT = c.AK_COMM_DEFAULT_DISCOVERY_PORT;

const AK_COMM_SETTINGS_MAX_STRING_SIZE = c.WWISEC_AK_COMM_SETTINGS_MAX_STRING_SIZE;
const AK_COMM_SETTINGS_MAX_URL_SIZE = c.WWISEC_AK_COMM_SETTINGS_MAX_URL_SIZE;

pub const AkCommSettings = extern struct {
    ports: Ports = .{},
    comm_system: AkCommSystem = .socket,
    init_system_lib: bool = false,
    app_network_name: [AK_COMM_SETTINGS_MAX_STRING_SIZE]u8 = @splat(0),
    comm_proxy_server_url: [AK_COMM_SETTINGS_MAX_URL_SIZE]u8 = @splat(0),

    pub const AkCommSystem = enum(zig.DefaultEnumType) {
        socket,
        htcs,
    };

    pub const Ports = extern struct {
        discovery_broadcast: u16 = AK_COMM_DEFAULT_DISCOVERY_PORT,
        command: u16 = AK_COMM_DEFAULT_DISCOVERY_PORT + 1,

        pub inline fn fromC(value: c.WWISEC_AkCommSettings_Ports) Ports {
            return zig.reinterpretCast(Ports, value);
        }

        pub inline fn toC(self: Ports) c.WWISEC_AkCommSettings_Ports {
            return zig.reinterpretCast(c.WWISEC_AkCommSettings_Ports, self);
        }

        comptime {
            std.debug.assert(@sizeOf(Ports) == @sizeOf(c.WWISEC_AkCommSettings_Ports));
        }
    };

    pub fn setAppNetworkName(self: *AkCommSettings, app_network_name: []const u8) void {
        @memset(self.app_network_name[0..], 0);
        std.mem.copyForwards(u8, self.app_network_name[0..], app_network_name);
    }

    pub fn setCommProxyServelURL(self: *AkCommSettings, comm_proxy_server_url: []const u8) void {
        @memset(self.comm_proxy_server_url[0..], 0);
        std.mem.copyForwards(u8, self.app_network_name[0..], comm_proxy_server_url);
    }

    pub inline fn fromC(value: c.WWISEC_AkCommSettings) AkCommSettings {
        return zig.reinterpretCast(AkCommSettings, value);
    }

    pub inline fn toC(self: AkCommSettings) c.WWISEC_AkCommSettings {
        return zig.reinterpretCast(c.WWISEC_AkCommSettings, self);
    }

    comptime {
        std.debug.assert(@sizeOf(AkCommSettings) == @sizeOf(c.WWISEC_AkCommSettings));
        std.debug.assert(@offsetOf(AkCommSettings, "init_system_lib") == @offsetOf(c.WWISEC_AkCommSettings, "bInitSystemLib"));
    }
};

pub fn init(in_settings: *const AkCommSettings) zig.WwiseError!void {
    return zig.handleAkResult(
        c.WWISEC_AK_Comm_Init(@ptrCast(in_settings)),
    );
}

pub fn getDefaultInitSettings(out_settings: *AkCommSettings) !void {
    c.WWISEC_AK_Comm_GetDefaultInitSettings(@ptrCast(out_settings));
}

pub fn term() void {
    c.WWISEC_AK_Comm_Term();
}

pub fn reset() zig.WwiseError!void {
    return zig.handleAkResult(
        c.WWISEC_AK_Comm_Reset(),
    );
}

pub fn getCurrentSettings() *const AkCommSettings {
    return @ptrCast(c.WWISEC_AK_Comm_GetCurrentSettings());
}

pub fn getCommandPort() u16 {
    return c.WWISEC_AK_Comm_GetCommandPort();
}

comptime {
    @setEvalBranchQuota(5000);
    @import("std").testing.refAllDecls(@This());

    zig.refWwiseMarshalling(@This());
}
