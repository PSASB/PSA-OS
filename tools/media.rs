//! Twilight media builder. Compile with rustc --edition=2021 -O.
use std::{env, fs::{File, OpenOptions}, io::{self, Read, Write}, path::Path, process::Command};

const IMAGE: &str = "Twilight-0.4.1.iso";
const PART: u64 = 1_879_048_192;

fn check(ok: bool, msg: &str) -> io::Result<()> {
    if ok { Ok(()) } else { Err(io::Error::new(io::ErrorKind::InvalidData, msg)) }
}

fn assemble<W: Write>(dir: &Path, count: usize, size: u64, out: &mut W) -> io::Result<u64> {
    check((2..=5).contains(&count), "expected two to five parts")?;
    let mut buf = vec![0; 4 * 1024 * 1024];
    let mut total = 0;
    for n in 1..=count {
        let name = format!("{IMAGE}.{n:03}");
        let mut part = File::open(dir.join(&name))?;
        let len = part.metadata()?.len();
        check(len > 0 && len <= size && (n == count || len == size), "wrong segment length")?;
        let mut copied = 0;
        loop {
            let used = part.read(&mut buf)?;
            if used == 0 { break; }
            out.write_all(&buf[..used])?;
            copied += used as u64;
        }
        check(copied == len, "segment changed while reading")?;
        total += copied;
        println!("{name}: {copied} bytes");
    }
    out.flush()?;
    Ok(total)
}

fn validate_stage(stage: &Path) -> io::Result<()> {
    check(!stage.join("Autounattend.xml").exists(), "lab answer file in ISO root")?;
    for file in ["boot/etfsboot.com", "efi/microsoft/boot/efisys.bin", "sources/boot.wim",
                 "sources/install.esd", "setup.exe"] {
        check(stage.join(file).metadata()?.len() > 0, file)?;
    }
    check(!stage.join("sources/install.wim").exists(), "ambiguous Windows image")?;
    for file in ["PSA-OS.exe", "Connect-Shells.ps1", "Performance.ps1", "PSA.ps1", "Set up PSA OS.cmd"] {
        let top = std::fs::read(stage.join("PSA-Core").join(file))?;
        let oem = std::fs::read(stage.join("sources/$OEM$/$1/PSA-Core").join(file))?;
        check(!top.is_empty() && top == oem, "missing or inconsistent PSA files")?;
    }
    Ok(())
}

fn master(stage: &Path, tool: &Path, output: &Path) -> io::Result<()> {
    validate_stage(stage)?;
    check(!output.exists(), "refusing to replace an existing ISO")?;
    let bios = stage.join("boot/etfsboot.com");
    let efi = stage.join("efi/microsoft/boot/efisys.bin");
    let boot = format!("-bootdata:2#p0,e,b{}#pEF,e,b{}", bios.display(), efi.display());
    let status = Command::new(tool)
        .args(["-m", "-o", "-u2", "-udfver102", "-lPSA_TWILIGHT"])
        .arg(boot).arg(stage).arg(output).status()?;
    check(status.success() && output.metadata()?.len() > 0, "ADK mastering failed")
}

fn main() -> io::Result<()> {
    let args: Vec<String> = env::args().skip(1).collect();
    match args.as_slice() {
        [op, count, output] if op == "join" => {
            let n = count.parse().unwrap_or(0);
            check((2..=5).contains(&n), "invalid part count")?;
            let mut file = OpenOptions::new().create_new(true).write(true).open(output)?;
            let result = assemble(Path::new("."), n, PART, &mut file)
                .and_then(|len| { file.sync_all()?; Ok(len) });
            drop(file);
            if result.is_err() { let _ = std::fs::remove_file(output); }
            println!("Assembled {} bytes. Verify SHA256SUMS before use.", result?);
            Ok(())
        }
        [op, stage, tool, output] if op == "master" =>
            master(Path::new(stage), Path::new(tool), Path::new(output)),
        _ => check(false, "usage: media join COUNT OUTPUT | media master STAGE OSCDIMG OUTPUT")
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::fs;
    #[test]
    fn joins_in_order_and_rejects_missing_or_short_parts() -> io::Result<()> {
        let dir = env::temp_dir().join(format!("twilight-join-{}", std::process::id()));
        fs::create_dir(&dir)?;
        let first = dir.join(format!("{IMAGE}.001"));
        let last = dir.join(format!("{IMAGE}.002"));
        let mut out = Vec::new();
        fs::write(&first, b"abcd")?;
        assert!(assemble(&dir, 2, 4, &mut Vec::new()).is_err());
        fs::write(&last, b"ef")?;
        assert_eq!(assemble(&dir, 2, 4, &mut out)?, 6);
        assert_eq!(out, b"abcdef");
        fs::write(&first, b"ab")?;
        assert!(assemble(&dir, 2, 4, &mut Vec::new()).is_err());
        fs::remove_file(first)?;
        fs::remove_file(last)?;
        fs::remove_dir(dir)
    }
    #[test]
    fn rejects_invalid_counts() {
        for n in [0, 1, 6] {
            assert!(assemble(Path::new("."), n, PART, &mut Vec::new()).is_err());
        }
    }
}