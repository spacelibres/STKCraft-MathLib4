use sha2::{Digest, Sha256};
use std::{fs, path::Path};
use stkcraft_mathlib4::{RELATIVE_LEAN, RELATIVE_SHA256};

#[test]
fn relative_digest_and_order_are_pinned() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let bytes = fs::read(root.join("formal/GeoCalc/Relative.lean")).unwrap();
    assert_eq!(bytes, RELATIVE_LEAN);
    assert_eq!(format!("{:x}", Sha256::digest(&bytes)), RELATIVE_SHA256);
    let text = std::str::from_utf8(&bytes).unwrap();
    assert!(text.starts_with("import Mathlib\n"));
    assert!(
        !text
            .split(|c: char| !c.is_alphanumeric() && c != '_')
            .any(|s| matches!(s, "sorry" | "admit" | "axiom" | "native_decide"))
    );
    let names: Vec<_> = text
        .lines()
        .filter_map(|l| l.strip_prefix("#print axioms Stkcraft.GeoCalc."))
        .collect();
    assert_eq!(
        names,
        [
            "relative_radius",
            "relative_axis_positive",
            "relative_axis_negative",
            "relative_reverse",
            "relative_ra",
            "relative_dec",
            "relative_speed"
        ]
    );
    for name in names {
        assert!(text.contains(&format!("theorem {name} ")));
    }
}
