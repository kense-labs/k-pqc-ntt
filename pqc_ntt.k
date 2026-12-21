namespace pqc_ntt;

import std;
import .internal.pqc_ntt_core;

struct NttResult {
    ok:       bool    = false,
    rc:       i64     = 0,
    product:  i64[16] = [0; 16],
    checksum: i64     = 0,
}

fn ntt_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "coefficient outside canonical field range [0, 3329)"; }
    if rc == 2 { return "unsupported NTT operation mode"; }
    return "unknown ntt error";
}

inline fn forward(a: i64[16]) -> i64[16] {
    return pqc_ntt_core::ntt_forward(a);
}

inline fn inverse(a: i64[16]) -> i64[16] {
    return pqc_ntt_core::ntt_inverse(a);
}

inline fn schoolbook(a: i64[16], b: i64[16]) -> i64[16] {
    return pqc_ntt_core::schoolbook_negacyclic(a, b);
}

// mode 0 = NTT negacyclic multiply, mode 1 = INTT(NTT(a)) identity check
inline fn ntt_multiply(a: i64[16], b: i64[16], mode: i64) -> NttResult {
    if mode < 0 || mode > 1 {
        return NttResult { ok: false, rc: 2, .. };
    }
    for i in 0..16 {
        if a[i] < 0 || a[i] >= pqc_ntt_core::Q || b[i] < 0 || b[i] >= pqc_ntt_core::Q {
            return NttResult { ok: false, rc: 1, .. };
        }
    }
    if mode == 1 {
        let rt = pqc_ntt_core::ntt_inverse(pqc_ntt_core::ntt_forward(a));
        var cs: i64 = 0;
        for i in 0..16 { cs = pqc_ntt_core::mod_p1e9(cs * 31 + rt[i]); }
        return NttResult { ok: true, rc: 0, product: rt, checksum: cs };
    }
    let fa = pqc_ntt_core::ntt_forward(a);
    let fb = pqc_ntt_core::ntt_forward(b);
    var fc: i64[16] = [0; 16];
    for i in 0..16 {
        fc[i] = pqc_ntt_core::red_q(fa[i] * fb[i]);
    }
    let prod = pqc_ntt_core::ntt_inverse(fc);
    var cs: i64 = 0;
    for i in 0..16 { cs = pqc_ntt_core::mod_p1e9(cs * 31 + prod[i]); }
    return NttResult { ok: true, rc: 0, product: prod, checksum: cs };
}
