use std::process::Command;

#[test]
fn headless_search_and_version_have_capturable_json_and_dry_run_never_edits() {
    let exe = env!("CARGO_BIN_EXE_veloedit");
    let path = std::env::temp_dir().join(format!("veloedit-cli-{}.txt", std::process::id()));
    std::fs::write(&path, b"hello there hello").unwrap();
    let call = |args: &[&str]| Command::new(exe).args(args).output().unwrap();
    let input = path.to_str().unwrap();
    let found = call(&[input, "--find", "hello", "--headless"]);
    let dry = call(&[input, "--insert-zeroes", "3", "--dry-run"]);
    let invalid = call(&["--headless"]);
    let version = call(&["--version", "--json"]);
    let bytes = std::fs::read(&path).unwrap();
    std::fs::remove_file(&path).unwrap();

    assert!(found.status.success(), "{:?}", found.stderr);
    let result = String::from_utf8(found.stdout).unwrap();
    assert!(result.contains("\"count\":2"), "{result}");
    assert!(result.contains("\"offsets\":[0,12]"), "{result}");
    assert_eq!(dry.status.code(), Some(2));
    assert!(dry.stdout.is_empty());
    assert_eq!(bytes, b"hello there hello");
    assert_eq!(invalid.status.code(), Some(2));
    assert!(version.status.success());
    assert_eq!(
        String::from_utf8(version.stdout).unwrap().trim(),
        concat!(
            "{\"name\":\"VeloEdit\",\"version\":\"",
            env!("CARGO_PKG_VERSION"),
            "\"}"
        )
    );
}

#[test]
fn inspect_and_replace_copy_share_the_engine_without_overwriting_files() {
    let exec = env!("CARGO_BIN_EXE_veloedit");
    let root = std::env::temp_dir().join(format!("veloedit-cli-copy-{}", std::process::id()));
    std::fs::create_dir(&root).unwrap();
    let source = root.join("source.txt");
    let dest = root.join("dest.txt");
    let refused = root.join("refused.txt");
    let original = b"\xef\xbb\xbfhello hello";
    std::fs::write(&source, original).unwrap();
    let source_arg = source.to_str().unwrap();
    let dest_arg = dest.to_str().unwrap();
    let run = |args: &[&str]| Command::new(exec).args(args).output().unwrap();
    let report = run(&[source_arg, "--inspect"]);
    assert!(report.status.success(), "{:?}", report.stderr);
    let report = String::from_utf8(report.stdout).unwrap();
    assert!(report.contains("\"size_bytes\":14"), "{report}");
    assert!(report.contains("\"bom_bytes\":3"), "{report}");

    let run = |from, to, needle| {
        run(&[
            from,
            "--replace-copy",
            needle,
            "--with",
            "done",
            "--out",
            to,
            "--json",
        ])
    };
    let report = run(source_arg, dest_arg, "hello");
    assert!(
        report.status.success(),
        "{}",
        String::from_utf8_lossy(&report.stderr)
    );
    let report = String::from_utf8(report.stdout).unwrap();
    assert!(report.contains("\"replacements\":2"), "{report}");
    assert_eq!(std::fs::read(&source).unwrap(), original);
    assert_eq!(std::fs::read(&dest).unwrap(), b"\xef\xbb\xbfdone done");
    let report = run(source_arg, dest_arg, "other");
    assert_eq!(report.status.code(), Some(2));
    assert_eq!(std::fs::read(&dest).unwrap(), b"\xef\xbb\xbfdone done");

    std::fs::write(&source, vec![b'x'; 10_001]).unwrap();
    let report = run(source_arg, refused.to_str().unwrap(), "x");
    assert_eq!(report.status.code(), Some(2));
    assert!(!refused.exists());
    assert_eq!(std::fs::read_dir(&root).unwrap().count(), 2);
    std::fs::remove_file(&source).unwrap();
    std::fs::remove_file(&dest).unwrap();
    std::fs::remove_dir(&root).unwrap();
}
