import SwiftUI

/// Ajustes: versão, carimbo do build do CI, unidade de peso e corpo do avatar
/// (só salvam).
struct AjustesView: View {
    @AppStorage("unidadeDePeso") private var unidade = "kg"
    @AppStorage("corpo") private var corpo = "mulher"

    var body: some View {
        NavigationStack {
            Form {
                Section("App") {
                    LabeledContent("Versão", value: versao)
                    LabeledContent("Build", value: carimbo)
                }
                Section("Avatar") {
                    Picker("Corpo", selection: $corpo) {
                        Text("Mulher").tag("mulher")
                        Text("Homem").tag("homem")
                    }
                    .pickerStyle(.segmented)
                }
                Section("Unidade de peso") {
                    Picker("Unidade", selection: $unidade) {
                        Text("Quilogramas (kg)").tag("kg")
                        Text("Libras (lb)").tag("lb")
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Ajustes")
        }
    }

    private var versao: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "?"
    }

    /// Carimbo que o CI grava no Info.plist (o commit do build).
    private var carimbo: String {
        (Bundle.main.object(forInfoDictionaryKey: "LibertyXTreinoBuild") as? String) ?? "dev"
    }
}