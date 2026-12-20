import com.android.apksig.ApkSigner;
import java.io.File;
import java.io.FileInputStream;
import java.security.KeyStore;
import java.security.PrivateKey;
import java.security.cert.X509Certificate;
import java.util.ArrayList;
import java.util.List;

public class SignApk {
    public static void main(String[] args) throws Exception {
        File in = new File(args[0]);
        File out = new File(args[1]);
        char[] ksPass = args[2].toCharArray();
        String alias = args[3];
        char[] keyPass = args[4].toCharArray();

        KeyStore ks = KeyStore.getInstance("PKCS12");
        try (FileInputStream fis = new FileInputStream(args[5])) {
            ks.load(fis, ksPass);
        }
        PrivateKey key = (PrivateKey) ks.getKey(alias, keyPass);
        X509Certificate cert = (X509Certificate) ks.getCertificate(alias);

        List<ApkSigner.SignerConfig> configs = new ArrayList<>();
        configs.add(new ApkSigner.SignerConfig.Builder("CERT", key,
                java.util.Collections.singletonList(cert)).build());

        ApkSigner signer = new ApkSigner.Builder(configs)
                .setInputApk(in)
                .setOutputApk(out)
                .setV1SigningEnabled(true)
                .setV2SigningEnabled(true)
                .setV3SigningEnabled(true)
                .build();
        signer.sign();
        System.out.println("signed -> " + out.getAbsolutePath() + " (" + out.length() + " bytes)");
    }
}
