use sha2::{Digest, Sha256};
use std::{fs, path::Path};
use stkcraft_mathlib4::{DECIMAL64_LEAN, DECIMAL64_SHA256};

#[test]
fn decimal_proof_uses_original_bytes_and_the_shared_binary64_model() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let file = fs::read(root.join("formal/GeoCalc/Decimal64.lean")).unwrap();
    assert_eq!(file, DECIMAL64_LEAN);
    assert_eq!(format!("{:x}", Sha256::digest(&file)), DECIMAL64_SHA256);
    let text = std::str::from_utf8(&file).unwrap();
    assert!(text.starts_with("import GeoCalc.Binary64\n"));
    assert!(text.contains("binary64_certificate ") && text.contains("binary64_unique "));
    for forbidden in ["sorry", "axiom", "admit", "native_decide"] {
        assert!(
            !text
                .split(|c: char| !c.is_alphanumeric() && c != '_')
                .any(|word| word == forbidden)
        );
    }
    let names: Vec<_> = text
        .lines()
        .filter_map(|l| l.strip_prefix("#print axioms Stkcraft.GeoCalc."))
        .collect();
    assert_eq!(
        names,
        [
            "decimal_fold",
            "decimal_append",
            "decimal_scale",
            "decimal_denominator",
            "decimal64_certificate",
            "decimal64_unique",
        ]
    );
    for name in names {
        assert!(text.contains(&format!("theorem {name} ")));
    }
}
