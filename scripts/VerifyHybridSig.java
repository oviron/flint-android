import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Base64;
import java.util.List;
import org.bouncycastle.math.ec.rfc8032.Ed25519;
import org.bouncycastle.pqc.crypto.mldsa.MLDSAParameters;
import org.bouncycastle.pqc.crypto.mldsa.MLDSAPublicKeyParameters;
import org.bouncycastle.pqc.crypto.mldsa.MLDSASigner;

public final class VerifyHybridSig {
  private static final String ED25519_PREFIX = "ed25519:";
  private static final String MLDSA65_PREFIX = "mldsa65:";

  private static byte[][] parseLines(Path path, boolean requireVersion) throws Exception {
    List<String> lines = Files.readAllLines(path).stream()
        .map(String::trim)
        .filter(s -> !s.isEmpty())
        .toList();
    int expected = requireVersion ? 3 : 2;
    if (lines.size() != expected) {
      throw new IllegalArgumentException("Invalid hybrid format in " + path);
    }
    if (requireVersion && !"v1".equals(lines.get(0))) {
      throw new IllegalArgumentException("Unsupported version in " + path + ": " + lines.get(0));
    }
    List<String> payload = requireVersion ? lines.subList(1, lines.size()) : lines;
    byte[] ed = null;
    byte[] ml = null;
    for (String line : payload) {
      if (line.startsWith(ED25519_PREFIX) && ed == null) {
        ed = Base64.getDecoder().decode(line.substring(ED25519_PREFIX.length()));
      } else if (line.startsWith(MLDSA65_PREFIX) && ml == null) {
        ml = Base64.getDecoder().decode(line.substring(MLDSA65_PREFIX.length()));
      } else {
        throw new IllegalArgumentException("Unexpected line in " + path);
      }
    }
    if (ed == null || ml == null) {
      throw new IllegalArgumentException("Missing ed25519 or mldsa65 in " + path);
    }
    return new byte[][] { ed, ml };
  }

  public static void main(String[] args) throws Exception {
    if (args.length != 3) {
      System.err.println("Usage: VerifyHybridSig <pub> <file> <sig>");
      System.exit(2);
    }
    byte[][] pub = parseLines(Path.of(args[0]), false);
    byte[][] sig = parseLines(Path.of(args[2]), true);
    byte[] data = Files.readAllBytes(Path.of(args[1]));

    if (pub[0].length != Ed25519.PUBLIC_KEY_SIZE || sig[0].length != Ed25519.SIGNATURE_SIZE) {
      System.err.println("Invalid Ed25519 key or signature length");
      System.exit(1);
    }
    boolean edOk = Ed25519.verify(sig[0], 0, pub[0], 0, data, 0, data.length);
    if (!edOk) {
      System.err.println("Ed25519 verification failed");
      System.exit(1);
    }

    MLDSASigner mlVerifier = new MLDSASigner();
    mlVerifier.init(false, new MLDSAPublicKeyParameters(MLDSAParameters.ml_dsa_65, pub[1]));
    mlVerifier.update(data, 0, data.length);
    if (!mlVerifier.verifySignature(sig[1])) {
      System.err.println("ML-DSA-65 verification failed");
      System.exit(1);
    }
  }
}
