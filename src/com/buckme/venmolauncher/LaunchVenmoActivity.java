package com.buckme.venmolauncher;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.widget.Toast;

/**
 * Transparent zero-UI launcher activity that opens Venmo immediately and finishes itself.
 */
public class LaunchVenmoActivity extends Activity {

    private static final String VENMO_PACKAGE = "com.venmo";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        // 1. Primary path: launch Venmo directly by package name
        Intent launchIntent = getPackageManager().getLaunchIntentForPackage(VENMO_PACKAGE);
        if (launchIntent != null) {
            launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(launchIntent);
            finishSilently();
            return;
        }

        // 2. Secondary path: try Venmo deep-link scheme
        try {
            Intent deepLink = new Intent(Intent.ACTION_VIEW, Uri.parse("venmo://"));
            deepLink.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(deepLink);
            finishSilently();
            return;
        } catch (ActivityNotFoundException ignored) {
            // Fall through to Play Store prompt
        }

        // 3. Fallback: Venmo is not installed -> open Google Play listing
        Toast.makeText(this, "Venmo isn't installed — opening Play Store", Toast.LENGTH_SHORT).show();
        try {
            Intent market = new Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=" + VENMO_PACKAGE));
            market.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(market);
        } catch (ActivityNotFoundException e) {
            Intent webStore = new Intent(
                Intent.ACTION_VIEW,
                Uri.parse("https://play.google.com/store/apps/details?id=" + VENMO_PACKAGE)
            );
            webStore.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(webStore);
        }
        finishSilently();
    }

    @SuppressWarnings("deprecation")
    private void finishSilently() {
        finish();
        overridePendingTransition(0, 0);
    }
}
