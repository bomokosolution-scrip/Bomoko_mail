package com.bomoko.mail

import android.accounts.AccountManager
import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.bomoko.mail/accounts"
    private val CHOOSE_ACCOUNT_REQUEST_CODE = 9100
    private var chooseAccountResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "chooseAccount" -> openAccountPicker(result)
                else -> result.notImplemented()
            }
        }
    }

    // Depuis Android 8.0 (Oreo), AccountManager.getAccounts() ne renvoie plus
    // les comptes Google a une app tierce : la visibilite des comptes est
    // restreinte par le systeme pour des raisons de confidentialite, et ce
    // meme avec la permission GET_ACCOUNTS accordee. La seule methode
    // officielle encore fonctionnelle est le selecteur de comptes natif
    // (boite de dialogue systeme), qui affiche tous les comptes de
    // l'appareil et renvoie celui choisi par l'utilisateur.
    private fun openAccountPicker(result: MethodChannel.Result) {
        if (chooseAccountResult != null) {
            result.error("BUSY", "Une selection est deja en cours", null)
            return
        }
        chooseAccountResult = result
        try {
            val intent = AccountManager.newChooseAccountIntent(
                null, null, null, null, null, null, null
            )
            startActivityForResult(intent, CHOOSE_ACCOUNT_REQUEST_CODE)
        } catch (e: Exception) {
            chooseAccountResult = null
            result.error("NO_PICKER", "Impossible d'ouvrir le selecteur de comptes", e.message)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == CHOOSE_ACCOUNT_REQUEST_CODE) {
            if (resultCode == Activity.RESULT_OK && data != null) {
                val name = data.getStringExtra(AccountManager.KEY_ACCOUNT_NAME)
                chooseAccountResult?.success(name)
            } else {
                chooseAccountResult?.success(null)
            }
            chooseAccountResult = null
        }
    }
}
