const std = @import("std");
var debug_allocator: std.heap.DebugAllocator(.{}) = .init;
const allocator = debug_allocator.allocator();

var r_buf: [1024]u8 = undefined;
var reader = std.fs.File.stdin().reader(&r_buf);
var w_buf: [1024]u8 = undefined;
var writer = std.fs.File.stdout().writer(&w_buf);

const stdin = &reader.interface;
const stdout = &writer.interface;

pub fn main()!void{
    stdout.print("Whats your head? ",.{}) catch |err|{
        printErrAndLeave(err);
    };
    stdout.flush() catch |err|{
        printErrAndLeave(err);
    };
    var input = try stdin.takeDelimiterInclusive('\n');
    var head = try Node.init(allocator);

    for(0..stdin.seek, input)|_, v|{
        if(std.ascii.isDigit(v)){
            const num = (v - 48);
            try head.array_list.append(allocator, @intCast(num));
        }
    }

    stdout.print("Whats your second? ",.{}) catch |err|{
        printErrAndLeave(err);
    };
    stdout.flush() catch |err|{
        printErrAndLeave(err);
    };
    input = try stdin.takeDelimiterInclusive('\n');

    var second = try Node.init(allocator);
    
    for(0..stdin.end, input)|_, v|{
        if(std.ascii.isDigit(v)){
            const num = (v - 48);
            try second.array_list.append(allocator, @intCast(num));
        }
    }
    head.next = second;

    var current: ?*Node = head;
    while(current)|node|{
        for(node.array_list.items)|item|{
            std.debug.print("{d} ",.{item});
        }
        std.debug.print("\n",.{});
        current = node.next;
    }
    
    current = head;
    while(current)|node|{
        node.deinit(allocator);
        current = node.next;
        if(node.next != null) return;
    }
    const leaks = debug_allocator.deinit();
    std.debug.print("{any}\n",.{leaks});
}

const Node = struct{
    array_list: std.ArrayList(i8),
    next: ?*Node,
    pub fn init(alloc: std.mem.Allocator)!*Node{
        const node = try alloc.create(Node);
        node.* = .{
            .array_list = .empty,
            .next = null,
        };
        return node;
    }
    pub fn deinit(self: *Node, alloc: std.mem.Allocator)void{
        self.array_list.deinit(alloc); 
        alloc.destroy(self);
    }
};

fn printErrAndLeave(err: anyerror)void{
    std.debug.print("error occur: {s}\n",.{@errorName(err)});
    std.posix.exit(1);
}
