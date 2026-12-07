const c = @import("wwise_c");
const settings = @import("settings.zig");
const std = @import("std");
const zig = @import("zig.zig");

pub const InitSettings = extern struct {
    execution_time_usec: u32 = 0,
    num_worker_threads: u32 = 2,
    thread_worker_properties: ?[*]settings.AkThreadProperties = null,

    pub fn fromC(value: c.WWISEC_AK_JobWorkerMgr_InitSettings) InitSettings {
        return zig.reinterpretCast(InitSettings, value);
    }

    pub fn toC(self: InitSettings) c.WWISEC_AK_JobWorkerMgr_InitSettings {
        return zig.reinterpretCast(c.WWISEC_AK_JobWorkerMgr_InitSettings, self);
    }

    pub fn getJobMgrSettings(self: *InitSettings) settings.AkJobMgrSettings {
        var raw_job_mgr_settings: c.WWISEC_AkJobMgrSettings = undefined;
        c.WWISEC_AK_JobWorkerMgr_InitSettings_GetJobMgrSettings(@ptrCast(self), &raw_job_mgr_settings);
        return settings.AkJobMgrSettings.fromC(raw_job_mgr_settings);
    }
};

pub fn getDefaultInitSettings(out_init_settings: *InitSettings) void {
    return c.WWISEC_AK_JobWorkerMgr_GetDefaultInitSettings(@ptrCast(out_init_settings));
}

pub fn isInnitialized() bool {
    return c.WWISEC_AK_JobWorkerMgr_IsInitialized();
}

pub fn initWorkers(in_impl_init_settings: *const InitSettings) zig.WwiseError!void {
    return zig.handleAkResult(
        c.WWISEC_AK_JobWorkerMgr_InitWorkers(@ptrCast(in_impl_init_settings)),
    );
}

pub fn termWorkers() void {
    c.WWISEC_AK_JobWorkerMgr_TermWorkers();
}

comptime {
    @setEvalBranchQuota(5000);
    @import("std").testing.refAllDecls(@This());

    zig.refWwiseMarshalling(@This());
}
