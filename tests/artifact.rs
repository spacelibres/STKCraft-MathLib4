//! Check the bytes delivered by the public Rust API against the proof checkout.
//! The separate STKCraft audit is responsible for Lean and the host bindings.
use serde_json::Value;
use sha2::{Digest, Sha256};
use std::{collections::BTreeMap, fs, path::Path};
use stkcraft_mathlib4::{SCOPED_V1_JSON, SCOPED_V1_SHA256};

#[test]
fn changelog_starts_at_the_package_and_descends_without_duplicates() {
    let history = include_str!("../CHANGELOG.md");
    let mut versions = history
        .lines()
        .filter(|line| line.starts_with("## "))
        .map(|line| {
            let label = line.split_ascii_whitespace().nth(1).unwrap();
            let mut parts = label.split('.').map(|s| s.parse::<u64>().unwrap());
            let version = (
                parts.next().unwrap(),
                parts.next().unwrap(),
                parts.next().unwrap(),
            );
            assert!(parts.next().is_none());
            (label, version)
        });
    let (first, mut previous) = versions.next().unwrap();
    assert_eq!(first, env!("CARGO_PKG_VERSION"));
    for (label, current) in versions {
        assert!(current < previous, "misordered release {label}");
        previous = current;
    }
}

#[test]
fn planetary_constants_have_separate_checked_evidence() {
    use stkcraft_mathlib4::{PCK_CONSTANTS_LEAN, PCK_CONSTANTS_SHA256};
    let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("formal/GeoCalc/PckConstants.lean");
    assert_eq!(fs::read(path).unwrap(), PCK_CONSTANTS_LEAN);
    assert_eq!(
        format!("{:x}", Sha256::digest(PCK_CONSTANTS_LEAN)),
        PCK_CONSTANTS_SHA256
    );
    let text = std::str::from_utf8(PCK_CONSTANTS_LEAN).unwrap();
    assert!(!text.contains("sorry") && !text.contains("axiom "));
    let names = [
        "pck_gm",
        "pck_radii",
        "pck_wrong_arity",
        "pck_not_positive",
        "pck_distance",
        "pck_nearest",
        "pck_even_neighbor",
    ];
    let audited: Vec<_> = text
        .lines()
        .filter_map(|l| l.strip_prefix("#print axioms Stkcraft.GeoCalc."))
        .collect();
    assert_eq!(audited, names);
    for name in names {
        assert!(text.contains(&format!("theorem {name} ")));
    }
}

#[test]
fn independent_ck_history_has_its_own_checked_source() {
    use stkcraft_mathlib4::{CK_HISTORY_LEAN, CK_HISTORY_SHA256};
    let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("formal/GeoCalc/CkHistory.lean");
    let src = fs::read(path).unwrap();
    assert_eq!(src, CK_HISTORY_LEAN);
    assert_eq!(
        format!("{:x}", Sha256::digest(CK_HISTORY_LEAN)),
        CK_HISTORY_SHA256
    );
    let text = std::str::from_utf8(&src).unwrap();
    assert!(!text.contains("sorry") && !text.contains("axiom "));
    let names = [
        "ck_scan_miss",
        "ck_scan_priority",
        "ck_batch_reset",
        "ck_batch_reverse",
        "ck_gap_earlier",
        "ck_gap_later",
        "ck_rate_change",
        "ck_rate_agree",
    ];
    let printed: Vec<_> = text
        .lines()
        .filter_map(|l| l.strip_prefix("#print axioms Stkcraft.GeoCalc."))
        .collect();
    assert_eq!(printed, names);
    for name in names {
        assert!(text.contains(&format!("theorem {name} ")));
    }
}

#[test]
fn ck_clock_witnesses_are_bound_to_the_binary64_inputs() {
    use stkcraft_mathlib4::{CK_WINDOW_LEAN, CK_WINDOW_SHA256};
    assert_eq!(
        format!("{:x}", Sha256::digest(CK_WINDOW_LEAN)),
        CK_WINDOW_SHA256
    );
    let text = std::str::from_utf8(CK_WINDOW_LEAN).unwrap();
    let names = [
        "ck_window",
        "ck_exact",
        "ck_endpoint_error",
        "ck_clock_offset",
        "ck_nearest_grid",
        "ck_lower_260",
        "ck_lower_6140",
        "ck_et_inverse",
        "ck_et_residual",
        "ck_et_units",
        "ck_et_exact",
        "ck_et_gap",
    ];
    let expected: Vec<_> = names
        .iter()
        .map(|name| format!("#print axioms Stkcraft.GeoCalc.{name}"))
        .collect();
    let actual: Vec<_> = text
        .lines()
        .filter(|l| l.starts_with("#print axioms"))
        .collect();
    assert_eq!(actual, expected);
    for name in names {
        assert!(text.contains(&format!("theorem {name} ")));
    }
    assert!(!text.contains("sorry") && !text.contains("axiom "));
    assert!(
        !std::str::from_utf8(SCOPED_V1_JSON)
            .unwrap()
            .contains("GeoCalc/CkWindow")
    );
    // Decode positive normal binary64 values into units of 2^-55 exactly.
    let units = |v: f64| {
        let bits = v.to_bits();
        let exponent = i32::try_from(bits >> 52).unwrap() - 1023;
        let mantissa = i128::from((bits & ((1 << 52) - 1)) | (1 << 52));
        assert!((-4..=12).contains(&exponent));
        let numerator = mantissa << (exponent + 4);
        assert_eq!(numerator % 2, 0);
        numerator / 2
    };
    for (t, m, excess) in [
        (260.1625_f64, 260.0625_f64, 819),
        (6140.1625, 6140.0625, 13107),
    ] {
        let r = 0.1_f64;
        let step = units(f64::from_bits(m.to_bits() + 1)) - units(m);
        assert_eq!(t - r, m);
        assert!(t - m > r);
        assert_eq!(units(t) - units(r) - units(m), excess);
        assert!(text.contains(&format!(
            "lowerWitness {} {} {} {} ",
            units(t),
            units(r),
            units(m),
            step
        )));
    }
}

#[test]
fn quaternion_source_and_named_audits_are_bound_separately() {
    use stkcraft_mathlib4::{QUATERNION_LEAN, QUATERNION_SHA256};
    assert_eq!(
        format!("{:x}", Sha256::digest(QUATERNION_LEAN)),
        QUATERNION_SHA256
    );
    let text = std::str::from_utf8(QUATERNION_LEAN).unwrap();
    let names = [
        "q_scale_bounds",
        "q_len_scale",
        "q_product_scale",
        "q_gram",
        "q_det",
        "q_rate_scale",
        "q_stress",
    ];
    let expected: Vec<_> = names
        .iter()
        .map(|name| format!("#print axioms Stkcraft.GeoCalc.{name}"))
        .collect();
    let actual: Vec<_> = text
        .lines()
        .filter(|l| l.starts_with("#print axioms"))
        .collect();
    assert_eq!(actual, expected);
    for name in names {
        assert!(text.contains(&format!("theorem {name} ")));
    }
    assert!(!text.contains("sorry") && !text.contains("axiom "));
    assert!(
        !std::str::from_utf8(SCOPED_V1_JSON)
            .unwrap()
            .contains("GeoCalc/Quaternion")
    );
}

#[test]
fn ck_layout_is_a_separate_seven_theorem_audit() {
    use stkcraft_mathlib4::{CK_LAYOUT_LEAN, CK_LAYOUT_SHA256};
    assert_eq!(
        format!("{:x}", Sha256::digest(CK_LAYOUT_LEAN)),
        CK_LAYOUT_SHA256
    );
    let text = std::str::from_utf8(CK_LAYOUT_LEAN).unwrap();
    let names = [
        "daf_record",
        "ck2_count",
        "ck_group",
        "ck_sample",
        "ck_extent",
        "ck6_directory",
        "ck6_range",
    ];
    assert_eq!(text.matches("#print axioms ").count(), names.len());
    for name in names {
        assert!(text.contains(&format!("theorem {name} ")));
        assert!(text.contains(&format!("#print axioms Stkcraft.GeoCalc.{name}\n")));
    }
    assert!(!text.contains("sorry") && !text.contains("axiom "));
    assert!(
        !std::str::from_utf8(SCOPED_V1_JSON)
            .unwrap()
            .contains("GeoCalc/CkLayout")
    );
}

#[test]
fn package_contains_exactly_the_reviewed_source_snapshot() {
    assert_eq!(
        format!("{:x}", Sha256::digest(SCOPED_V1_JSON)),
        SCOPED_V1_SHA256
    );
    let mut value: Value = serde_json::from_slice(SCOPED_V1_JSON).unwrap();
    value.sort_all_objects();
    let mut bytes = serde_json::to_vec(&value).unwrap();
    bytes.push(b'\n');
    assert_eq!(bytes.as_slice(), SCOPED_V1_JSON);
    assert_eq!(value["schema"], "stkcraft.mathlib4.scoped.v1");
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let mut sources = BTreeMap::new();
    // Enumerate repository files. Never resolve paths obtained from a document.
    for dir in ["formal", "formal/Stkcraft"] {
        for entry in fs::read_dir(root.join(dir)).unwrap() {
            let entry = entry.unwrap();
            if entry.file_type().unwrap().is_dir() {
                continue;
            }
            assert!(entry.file_type().unwrap().is_file());
            let text = fs::read_to_string(entry.path())
                .unwrap()
                .replace("\r\n", "\n");
            let name = format!("{dir}/{}", entry.file_name().to_str().unwrap());
            sources.insert(
                name,
                serde_json::json!({"text":text,"sha256":format!("{:x}",Sha256::digest(&text))}),
            );
        }
    }
    assert_eq!(sources.len(), 8);
    assert!(value["sources"] == serde_json::to_value(sources).unwrap());
    let claims = value["claims"].as_array().unwrap();
    assert_eq!(claims.len(), 50);
    for (id, name) in [
        ("frames.rotation.orbital", "Stkcraft.orbital_ntc"),
        ("num.difference.sampled", "Stkcraft.sampled_secants"),
    ] {
        let mut found = claims.iter().filter(|c| c["formulaId"] == id);
        let claim = found.next().unwrap();
        assert!(found.next().is_none());
        assert_eq!(claim["theorem"], name);
        assert_eq!(
            claim["axioms"],
            serde_json::json!(["propext", "Classical.choice", "Quot.sound"])
        );
        let source = value["sources"]["formal/Stkcraft/Scientific.lean"]["text"]
            .as_str()
            .unwrap();
        let declaration = format!(
            "-- formula {id}\n-- scope {}\n-- open {}\n{} := by",
            claim["scope"].as_str().unwrap(),
            claim["remaining"].as_str().unwrap(),
            claim["statement"].as_str().unwrap()
        );
        assert_eq!(source.matches(&declaration).count(), 1);
    }
    for claim in claims {
        for field in ["formulaId", "theorem", "statement", "scope", "remaining"] {
            assert!(claim[field].as_str().is_some_and(|s| !s.trim().is_empty()));
        }
        assert!(claim["axioms"].is_array());
        assert!(claim.get("certifiedOutput").is_none() && claim.get("inputsSha256").is_none());
    }
}

#[test]
fn cone_claim_covers_both_chords_and_retains_the_binary64_limits() {
    let bundle: Value = serde_json::from_slice(SCOPED_V1_JSON).unwrap();
    let mut rows = bundle["claims"]
        .as_array()
        .unwrap()
        .iter()
        .filter(|r| r["formulaId"] == "sensor.fov.conic");
    let claim = rows.next().unwrap();
    assert!(rows.next().is_none());
    assert_eq!(claim["theorem"], "Stkcraft.cone_half_chord");
    let statement = claim["statement"].as_str().unwrap();
    for term in [
        "x^2 + y^2 + z^2 = 1",
        "u^2 + v^2 + w^2 = 1",
        "0 < d",
        "d < 0",
        "(x-u)^2",
        "(x+u)^2",
        "Real.pi / 2",
        "Real.arccos d",
    ] {
        assert!(statement.contains(term), "missing {term}");
    }
    for term in ["Normalization", "binary64", "aperture", "pointing"] {
        assert!(claim["remaining"].as_str().unwrap().contains(term));
    }
    assert_eq!(
        claim["axioms"],
        serde_json::json!(["propext", "Classical.choice", "Quot.sound"])
    );
}

#[test]
fn covariance_claim_starts_at_the_21_raw_words_and_keeps_execution_obligations() {
    let value: Value = serde_json::from_slice(SCOPED_V1_JSON).unwrap();
    let claims: Vec<_> = value["claims"]
        .as_array()
        .unwrap()
        .iter()
        .filter(|claim| claim["formulaId"] == "stats.covariance.psd")
        .collect();
    assert_eq!(claims.len(), 1);
    let claim = claims[0];
    assert_eq!(claim["theorem"], "Stkcraft.covariance_packed64");
    let statement = claim["statement"]
        .as_str()
        .unwrap()
        .split_whitespace()
        .collect::<Vec<_>>()
        .join(" ");
    for text in [
        "Fin 21 → Fin (2^64)",
        "packedVerdict raw = none",
        "2047",
        "packedIndex",
        "(w k).reassemble = (raw k).val",
        "|(w k).coefficient| < (2:ℤ)^53",
        "packedVerdict raw = some true",
        "packedVerdict raw = some false",
        "Fin 6 → ℝ",
    ] {
        assert!(statement.contains(text), "missing {text}");
    }
    let remaining = claim["remaining"].as_str().unwrap();
    for text in ["Rust", "in-place", "integer", "statistical"] {
        assert!(remaining.contains(text));
    }
    assert_eq!(
        claim["axioms"],
        serde_json::json!(["propext", "Quot.sound", "Classical.choice"])
    );
}
