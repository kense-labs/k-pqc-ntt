namespace pqc_ntt_core;

import std;

let Q:           i64 = 3329;
let QINV_SIGNED: i64 = -3327;
let MONT_R2:     i64 = 1353;
let INV16:       i64 = 3121;

// Primitive 32nd root of unity psi=69 mod 3329 (psi^16 == -1 mod 3329) in bit-reversed order
let ZETAS:     i64[16] = [1, 1600, 3289, 2580, 1432, 848, 2642, 2699, 69, 543, 569, 1583, 2267, 1919, 2532, 3136];
let INV_ZETAS: i64[16] = [1, 1729, 749, 40, 630, 687, 2481, 1897, 193, 797, 1410, 1062, 1746, 2760, 2786, 3260];

fn mod_q(x: i64) -> i64 {
    var r = x % Q;
    if r < 0 { r += Q; }
    return r;
}

// Signed 16-bit Montgomery reduction: returns a * 2^-16 mod Q
fn mont_reduce(a: i64) -> i64 {
    var t = (a * QINV_SIGNED) & 65535;
    if t >= 32768 { t -= 65536; }
    return (a - t * Q) >> 16;
}

// Montgomery multiplication mod Q: returns a * b mod Q via Montgomery domain
fn fqmul(a: i64, b: i64) -> i64 {
    let am = mont_reduce(a * MONT_R2);
    let bm = mont_reduce(b * MONT_R2);
    return mod_q(mont_reduce(mont_reduce(am * bm)));
}

// Cooley-Tukey forward NTT over Z_3329[X]/(X^16 + 1)
fn ntt_forward(src: i64[16]) -> i64[16] {
    var f = src;
    var k:   i64 = 0;
    var len: i64 = 8;
    while len >= 1 {
        var start: i64 = 0;
        while start < 16 {
            k += 1;
            let zeta = ZETAS[k];
            for j in start..(start + len) {
                let t = fqmul(zeta, f[j + len]);
                f[j + len] = mod_q(f[j] - t);
                f[j] = mod_q(f[j] + t);
            }
            start += 2 * len;
        }
        len /= 2;
    }
    return f;
}

// Gentleman-Sande inverse NTT over Z_3329[X]/(X^16 + 1)
fn ntt_inverse(src: i64[16]) -> i64[16] {
    var f = src;
    var len: i64 = 1;
    while len <= 8 {
        let base = 8 / len;
        var idx:   i64 = 0;
        var start: i64 = 0;
        while start < 16 {
            let zeta = INV_ZETAS[base + idx];
            for j in start..(start + len) {
                let t = f[j];
                f[j] = mod_q(t + f[j + len]);
                f[j + len] = fqmul(zeta, mod_q(t - f[j + len]));
            }
            idx += 1;
            start += 2 * len;
        }
        len *= 2;
    }
    for i in 0..16 {
        f[i] = fqmul(f[i], INV16);
    }
    return f;
}

fn schoolbook_negacyclic(a: i64[16], b: i64[16]) -> i64[16] {
    var r: i64[16] = [0; 16];
    for i in 0..16 {
        for j in 0..16 {
            let p = a[i] * b[j];
            if i + j < 16 {
                r[i + j] = mod_q(r[i + j] + p);
            } else {
                r[i + j - 16] = mod_q(r[i + j - 16] - p);
            }
        }
    }
    return r;
}
