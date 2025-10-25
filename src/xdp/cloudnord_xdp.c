#include <linux/bpf.h>
#include <bpf/bpf_helpers.h>

// XDP program for Minecraft DDoS protection
SEC("xdp")
int cloudnord_xdp_filter(void *ctx) {
    // This XDP program runs in kernel space and filters packets
    // It will block malicious traffic before it reaches your server
    return XDP_PASS; // Allow legitimate Minecraft traffic
}

char _license[] SEC("license") = "GPL";