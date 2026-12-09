import io.github.oviron.flint.AarVerifier;
import java.io.File;
import java.nio.file.Files;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.List;

// AarVerifier as R8 shrinks it for the release APK (scripts/check_minified.sh),
// run on the pinned wrapper: it accepts the wrapper and refuses it changed,
// without its OpenPGP signature or with a broken hybrid one.
//   args: fingerprint, key ring (.asc), hybrid key, wrapper .aar, version, scratch dir
public class MinifiedAarVerifierCheck {
    public static void main(String[] a) throws Exception {
        AarVerifier verifier = new AarVerifier(
            a[0],
            Files.readAllBytes(new File(a[1]).toPath()),
            Files.readAllLines(new File(a[2]).toPath()));
        File aar = new File(a[3]);
        File asc = new File(a[3] + ".asc");
        File sig = new File(a[3] + ".sig");
        String version = a[4];
        File scratch = new File(a[5]);

        File changed = new File(scratch, "changed.aar");
        byte[] bytes = Files.readAllBytes(aar.toPath());
        bytes[bytes.length / 2] ^= 1;
        Files.write(changed.toPath(), bytes);
        File brokenSig = new File(scratch, "broken.sig");
        List<String> sigLines = Files.readAllLines(sig.toPath());
        sigLines.set(sigLines.size() - 1, new StringBuilder(sigLines.get(sigLines.size() - 1)).reverse().toString());
        Files.write(brokenSig.toPath(), sigLines);
        File missing = new File(scratch, "missing");

        int failed = 0;
        failed += expect("the pinned wrapper", verifier.reject(aar, asc, sig, sha256(aar), version), true);
        failed += expect("a changed wrapper", verifier.reject(changed, asc, sig, sha256(changed), version), false);
        failed += expect("no OpenPGP signature", verifier.reject(aar, missing, sig, sha256(aar), version), false);
        failed += expect("a broken hybrid signature", verifier.reject(aar, asc, brokenSig, sha256(aar), version), false);
        failed += expect("a hybrid signature named but absent", verifier.reject(aar, asc, missing, sha256(aar), version), false);
        if (failed > 0) System.exit(1);
    }

    static int expect(String name, String rejection, boolean accepted) {
        boolean ok = (rejection == null) == accepted;
        System.out.println((ok ? "ok    " : "FAIL  ") + name + ": " + (rejection == null ? "accepted" : rejection));
        return ok ? 0 : 1;
    }

    static String sha256(File f) throws Exception {
        return HexFormat.of().formatHex(
            MessageDigest.getInstance("SHA-256").digest(Files.readAllBytes(f.toPath())));
    }
}
