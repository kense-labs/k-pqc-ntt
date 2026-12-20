import std;
import pqc_ntt from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for mode in 0..3 {
        for seed in 0..4 {
            for oob in 0..2 {
                for shift in 0..3 {
                    var a: i64[16] = [0; 16];
                    var b: i64[16] = [0; 16];
                    for i in 0..16 {
                        a[i] = (i * (seed * 73 + 17) + shift * 211 + 5) % 3329;
                        b[i] = (i * (shift * 97 + 41) + seed * 151 + 9) % 3329;
                    }
                    if oob == 1 {
                        a[shift] = 3329;
                    }
                    let res = pqc_ntt::ntt_multiply(a, b, mode);
                    let exp = mode <= 1 && oob == 0;
                    var post = true;
                    if exp {
                        if mode == 0 {
                            let ref_p = pqc_ntt::schoolbook(a, b);
                            for i in 0..16 {
                                if res.product[i] != ref_p[i] { post = false; }
                            }
                        } else {
                            for i in 0..16 {
                                if res.product[i] != a[i] { post = false; }
                            }
                        }
                        if res.rc != 0 { post = false; }
                    } else if mode > 1 {
                        post = res.rc == 2;
                    } else {
                        post = res.rc == 1;
                    }
                    law(idx, exp, res.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
