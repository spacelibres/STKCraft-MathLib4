use sha2::{Digest, Sha256};
use std::{fs, path::Path};
use stkcraft_mathlib4::{OSCULATING_LEAN, OSCULATING_SHA256};

#[test]
fn osculating_digest_and_order_are_pinned() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let bytes = fs::read(root.join("formal/GeoCalc/Osculating.lean")).unwrap();
    assert_eq!(bytes, OSCULATING_LEAN);
    assert_eq!(format!("{:x}", Sha256::digest(&bytes)), OSCULATING_SHA256);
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
            "osc_momentum",
            "osc_eccentricity",
            "osc_eccentricity_energy",
            "osc_ellipse",
            "osc_parabola",
            "osc_hyperbola",
            "osc_periapsis"
        ]
    );
    for name in names {
        assert!(text.contains(&format!("theorem {name} ")));
    }
}
