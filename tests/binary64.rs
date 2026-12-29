use sha2::{Digest, Sha256};
use std::{fs, path::Path};

#[test]
fn binary64_audit_reuses_the_packed_word_and_pins_the_source() {
    use stkcraft_mathlib4::{BINARY64_LEAN, BINARY64_SHA256};

    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let file = fs::read(root.join("formal/GeoCalc/Binary64.lean")).unwrap();
    assert_eq!(file, BINARY64_LEAN);
    assert_eq!(format!("{:x}", Sha256::digest(&file)), BINARY64_SHA256);
    let text = std::str::from_utf8(&file).unwrap();
    assert!(text.starts_with("import Stkcraft.Scientific\n"));
    assert!(text.contains("packedWord ") && text.contains("packed_reassemble "));
    for forbidden in ["sorry", "axiom ", "admit", "native_decide"] {
        assert!(!text.contains(forbidden));
    }
    let names: Vec<_> = text
        .lines()
        .filter_map(|line| line.strip_prefix("#print axioms Stkcraft.GeoCalc."))
        .collect();
    assert_eq!(
        names,
        [
            "binary64_step",
            "binary64_order",
            "binary64_parity",
            "binary64_distance",
            "binary64_rounding",
            "binary64_unique",
            "binary64_exists",
            "binary64_certificate",
        ]
    );
    for name in names {
        assert!(text.contains(&format!("theorem {name} ")));
    }
}
