import std;
import pqc_ntt from "..";

fn main() {
    // 01. NTT multiplication exactly matches schoolbook negacyclic multiplication mod (X^16+1, 3329)
    var a: i64[16] = [0; 16];
    var b: i64[16] = [0; 16];
    for i in 0..16 {
        a[i] = (i * 317 + 19) % 3329;
        b[i] = (i * 521 + 73) % 3329;
    }
    let res = pqc_ntt::ntt_multiply(a, b, 0);
    let ref_p = pqc_ntt::schoolbook(a, b);
    assert(res.ok && res.rc == 0);
    for i in 0..16 { assert(res.product[i] == ref_p[i]); }

    // 02. Roundtrip INTT(NTT(a)) == a & canonical range rejection (coeff == 3329)
    let rt = pqc_ntt::ntt_multiply(a, b, 1);
    assert(rt.ok);
    for i in 0..16 { assert(rt.product[i] == a[i]); }

    var bad_a = a;
    bad_a[0] = 3329;
    let err = pqc_ntt::ntt_multiply(bad_a, b, 0);
    assert(!err.ok && err.rc == 1);
    assert(pqc_ntt::ntt_diagnostic(err.rc) == "coefficient outside canonical field range [0, 3329)");

    // 03. Invalid mode rejected; isolated call deterministic
    let bad_m = pqc_ntt::ntt_multiply(a, b, 5);
    assert(!bad_m.ok && bad_m.rc == 2);
    let res2 = pqc_ntt::ntt_multiply(a, b, 0);
    assert(res2.checksum == res.checksum);
    assert(pqc_ntt::ntt_diagnostic(2) == "unsupported NTT operation mode");
    assert(pqc_ntt::ntt_diagnostic(99) == "unknown ntt error");
    print("E2E OK");
}
