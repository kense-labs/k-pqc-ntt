namespace pqc_ntt_core;

import std;

let Q:     i64 = 3329;
let INV16: i64 = 3121;

// Primitive 32nd root of unity psi=69 mod 3329 (psi^16 == -1 mod 3329) in bit-reversed order
let ZETAS:     i64[16] = [1, 1600, 3289, 2580, 1432, 848, 2642, 2699, 69, 543, 569, 1583, 2267, 1919, 2532, 3136];
let INV_ZETAS: i64[16] = [1, 1729, 749, 40, 630, 687, 2481, 1897, 193, 797, 1410, 1062, 1746, 2760, 2786, 3260];

// Branchless lazy Barrett reduction (0 branches, 0 divs)
inline fn red_q(x: i64) -> i64 {
    return x - ((x * 1290167) >> 32) * 3329;
}

// Branchless canonical Barrett reduction into [0, 3329)
inline fn mod_q(x: i64) -> i64 {
    var r = x - ((x * 1290167) >> 32) * 3329;
    r -= if r >= 3329 { 3329 } else { 0 };
    r += if r < 0 { 3329 } else { 0 };
    return r;
}

inline fn fqmul(a: i64, b: i64) -> i64 {
    return mod_q(a * b);
}

// Fully unrolled lazy-Barrett 4-stage Cooley-Tukey forward NTT over Z_3329[X]/(X^16 + 1)
inline fn ntt_forward(src: i64[16]) -> i64[16] {
    var f = src;
    for j in 0..8 {
        let t = red_q(1600 * f[j + 8]);
        let u = f[j];
        f[j + 8] = u - t;
        f[j] = u + t;
    }
    for j in 0..4 {
        let t0 = red_q(3289 * f[j + 4]);  let u0 = f[j];     f[j + 4] = u0 - t0; f[j] = u0 + t0;
        let t1 = red_q(2580 * f[j + 12]); let u1 = f[j + 8]; f[j + 12] = u1 - t1; f[j + 8] = u1 + t1;
    }
    for j in 0..2 {
        let t0 = red_q(1432 * f[j + 2]);  let u0 = f[j];      f[j + 2] = u0 - t0; f[j] = u0 + t0;
        let t1 = red_q(848 * f[j + 6]);   let u1 = f[j + 4];  f[j + 6] = u1 - t1; f[j + 4] = u1 + t1;
        let t2 = red_q(2642 * f[j + 10]); let u2 = f[j + 8];  f[j + 10] = u2 - t2; f[j + 8] = u2 + t2;
        let t3 = red_q(2699 * f[j + 14]); let u3 = f[j + 12]; f[j + 14] = u3 - t3; f[j + 12] = u3 + t3;
    }
    var t: i64 = 0; var u: i64 = 0;
    t = red_q(69 * f[1]);    u = f[0];  f[1] = mod_q(u - t); f[0] = mod_q(u + t);
    t = red_q(543 * f[3]);   u = f[2];  f[3] = mod_q(u - t); f[2] = mod_q(u + t);
    t = red_q(569 * f[5]);   u = f[4];  f[5] = mod_q(u - t); f[4] = mod_q(u + t);
    t = red_q(1583 * f[7]);  u = f[6];  f[7] = mod_q(u - t); f[6] = mod_q(u + t);
    t = red_q(2267 * f[9]);  u = f[8];  f[9] = mod_q(u - t); f[8] = mod_q(u + t);
    t = red_q(1919 * f[11]); u = f[10]; f[11] = mod_q(u - t); f[10] = mod_q(u + t);
    t = red_q(2532 * f[13]); u = f[12]; f[13] = mod_q(u - t); f[12] = mod_q(u + t);
    t = red_q(3136 * f[15]); u = f[14]; f[15] = mod_q(u - t); f[14] = mod_q(u + t);
    return f;
}

// Fully unrolled lazy-Barrett 4-stage Gentleman-Sande inverse NTT over Z_3329[X]/(X^16 + 1)
inline fn ntt_inverse(src: i64[16]) -> i64[16] {
    var f = src;
    var u: i64 = 0; var v: i64 = 0;
    u = f[0];  v = f[1];  f[0] = u + v; f[1] = red_q(193 * (u - v));
    u = f[2];  v = f[3];  f[2] = u + v; f[3] = red_q(797 * (u - v));
    u = f[4];  v = f[5];  f[4] = u + v; f[5] = red_q(1410 * (u - v));
    u = f[6];  v = f[7];  f[6] = u + v; f[7] = red_q(1062 * (u - v));
    u = f[8];  v = f[9];  f[8] = u + v; f[9] = red_q(1746 * (u - v));
    u = f[10]; v = f[11]; f[10] = u + v; f[11] = red_q(2760 * (u - v));
    u = f[12]; v = f[13]; f[12] = u + v; f[13] = red_q(2786 * (u - v));
    u = f[14]; v = f[15]; f[14] = u + v; f[15] = red_q(3260 * (u - v));
    for j in 0..2 {
        let u0 = f[j];      let v0 = f[j + 2];  f[j] = u0 + v0; f[j + 2] = red_q(630 * (u0 - v0));
        let u1 = f[j + 4];  let v1 = f[j + 6];  f[j + 4] = u1 + v1; f[j + 6] = red_q(687 * (u1 - v1));
        let u2 = f[j + 8];  let v2 = f[j + 10]; f[j + 8] = u2 + v2; f[j + 10] = red_q(2481 * (u2 - v2));
        let u3 = f[j + 12]; let v3 = f[j + 14]; f[j + 12] = u3 + v3; f[j + 14] = red_q(1897 * (u3 - v3));
    }
    for j in 0..4 {
        let u0 = f[j];     let v0 = f[j + 4];  f[j] = u0 + v0; f[j + 4] = red_q(749 * (u0 - v0));
        let u1 = f[j + 8]; let v1 = f[j + 12]; f[j + 8] = u1 + v1; f[j + 12] = red_q(40 * (u1 - v1));
    }
    for j in 0..8 {
        let u0 = f[j];
        let v0 = f[j + 8];
        f[j] = mod_q((u0 + v0) * INV16);
        f[j + 8] = mod_q((u0 - v0) * 3229);
    }
    return f;
}

// Deferred-reduction zero-BCE negacyclic schoolbook reference
inline fn schoolbook_negacyclic(a: i64[16], b: i64[16]) -> i64[16] {
    var r: i64[16] = [0; 16];
    for k in 0..16 {
        var acc: i64 = 0;
        for j in 0..16 {
            let prod = a[j] * b[(k - j) & 15];
            acc += if j <= k { prod } else { -prod };
        }
        r[k] = mod_q(acc);
    }
    return r;
}

inline fn mod_p1e9(x: i64) -> i64 {
    let q = (x * 18014398) >> 54;
    let r = x - q * 1000000007;
    return if r >= 1000000007 { r - 1000000007 } else { r };
}
