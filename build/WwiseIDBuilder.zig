const std = @import("std");

write_file: *std.Build.Step.WriteFile,
file_path: std.Build.LazyPath,

const WwiseIDBuilder = @This();

pub const Options = struct {
    id_file_path: []const u8,
};

const NAMESPACE_KEYWORD = "namespace";
const AK_UNIQUE_ID_KEYWORD = "AkUniqueID";
const SPACE_COUNT = 4;
const OUTPUT_FILE_NAME = "wwise-ids.zig";

pub fn create(b: *std.Build, options: Options) !WwiseIDBuilder {
    const full_input_file_path = b.pathResolve(&.{options.id_file_path});

    const input_file = try std.Io.Dir.cwd().openFile(b.graph.io, full_input_file_path, .{});
    defer input_file.close(b.graph.io);

    var read_buffer: [8 * 1024]u8 = undefined;
    var file_reader = input_file.reader(b.graph.io, read_buffer[0..]);
    var reader = &file_reader.interface;

    var output_allocating_writer = std.Io.Writer.Allocating.init(b.allocator);
    defer output_allocating_writer.deinit();

    const writer = &output_allocating_writer.writer;

    var indent_factor: usize = 0;

    try writer.writeAll("pub const AK = @import(\"wwise-zig\");\n");

    var last_wrote_entry = true;

    while (reader.takeDelimiterInclusive('\n')) |line| {
        const end_brace_index_opt = std.mem.indexOf(u8, line, "}");
        if (end_brace_index_opt != null) {
            if (indent_factor > 0) {
                indent_factor -= 1;

                try writeIndent(writer, indent_factor);
                try writer.writeAll("};\n");
            }
        }

        const namespace_index_opt = std.mem.indexOf(u8, line, NAMESPACE_KEYWORD);
        if (namespace_index_opt) |namespace_index| {
            const comment_index_opt = std.mem.indexOf(u8, line, "//");
            if (comment_index_opt != null) {
                continue;
            }

            var start_name_index = namespace_index + NAMESPACE_KEYWORD.len + 1;
            while (start_name_index < line.len and (line[start_name_index] == ' ' or line[start_name_index] == '\t')) {
                start_name_index += 1;
            }

            var end_name_index = start_name_index;
            while (end_name_index < line.len and line[end_name_index] != '\r' and line[end_name_index] != '\n') {
                end_name_index += 1;
            }

            const name = line[start_name_index..end_name_index];
            if (std.mem.eql(u8, name, "AK")) {
                continue;
            }

            if (last_wrote_entry) {
                try writer.writeAll("\n");
            }

            try writeIndent(writer, indent_factor);
            try writer.print("pub const {s} = struct {{\n", .{name});

            last_wrote_entry = false;
            indent_factor += 1;
        }

        const unique_id_index_opt = std.mem.indexOf(u8, line, AK_UNIQUE_ID_KEYWORD);
        if (unique_id_index_opt) |unique_id_index| {
            var start_name_index = unique_id_index + AK_UNIQUE_ID_KEYWORD.len + 1;
            while (start_name_index < line.len and (line[start_name_index] == ' ' or line[start_name_index] == '\t')) {
                start_name_index += 1;
            }

            var end_name_index = start_name_index;
            while (end_name_index < line.len and line[end_name_index] != ' ') {
                end_name_index += 1;
            }

            const name = line[start_name_index..end_name_index];

            var start_number_index = end_name_index;
            while (start_number_index < line.len and line[start_number_index] != '=') {
                start_number_index += 1;
            }
            start_number_index += 1;
            while (start_number_index < line.len and (line[start_number_index] == ' ' or line[start_number_index] == '\t')) {
                start_number_index += 1;
            }

            var end_number_index = start_number_index;
            while (end_number_index < line.len and line[end_number_index] != 'U') {
                end_number_index += 1;
            }

            const number = line[start_number_index..end_number_index];
            try writeIndent(writer, indent_factor);
            try writer.print("pub const {s}: AK.AkUniqueID = {s};\n", .{ name, number });
            last_wrote_entry = true;
        }
    } else |err| switch (err) {
        error.EndOfStream => {},
        else => return err,
    }

    try writer.flush();

    const write_file_step = b.addWriteFiles();
    return .{
        .write_file = write_file_step,
        .file_path = write_file_step.add(OUTPUT_FILE_NAME, output_allocating_writer.written()),
    };
}

fn writeIndent(writer: *std.Io.Writer, indent_factor: usize) !void {
    const spaces_to_insert = indent_factor * SPACE_COUNT;
    _ = try writer.writeSplat(&.{" "}, spaces_to_insert);
}
