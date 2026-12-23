import SwiftUI
import UniformTypeIdentifiers
import UIKit

@main
struct JulioKey: App {
    var body: some Scene { WindowGroup { Inicio().preferredColorScheme(.dark) } }
}

struct Inicio: View {
    @Environment(\.scenePhase) var fase
    @State private var comprobar = false
    @State private var codigo = ""
    @State private var entrada = ""
    @State private var periodo = 0
    @State private var cantidad = "30"
    @State private var salida = ""
    @State private var mensaje = ""
    @State private var error = false
    @State private var ocupado = false
    @State private var importar = false
    @State private var borrar = false
    @FocusState private var foco: Bool
    private let oro = Color(red: 1, green: 0.81, blue: 0.47)
    private let fondo = Color(red: 0.075, green: 0.093, blue: 0.13)
    private let panel = Color(red: 0.12, green: 0.15, blue: 0.20)
    private let plazos = [0,7,15,30,90,180,365,-1]
    private var dias: Int { periodo == -1 ? (Int(cantidad) ?? -1) : periodo }
    private var plazoValido: Bool { periodo != -1 || (dias > 0 && dias <= 65534 - Licencias.hoy(Date())) }

    private func limpiar() { salida = ""; mensaje = ""; error = false }
    private func avisar(_ texto: String, fallo: Bool = false) { mensaje = texto; error = fallo }
    private func ejecutar(_ tarea: @escaping () throws -> String, genera: Bool = false) {
        foco = false
        limpiar()
        ocupado = true
        DispatchQueue.global(qos: .userInitiated).async {
            let resultado = Result { try tarea() }
            DispatchQueue.main.async {
                ocupado = false
                switch resultado {
                case .success(let texto):
                    if genera { salida = texto } else { avisar(texto) }
                case .failure(let e): avisar(e.localizedDescription, fallo: true)
                }
            }
        }
    }
    private func accion() {
        do {
            let id = try Licencias.dispositivo(codigo)
            let texto = entrada
            let n = dias
            if comprobar {
                _ = try Licencias.decodificar(texto)
                ejecutar { try Licencias.verificar(id, clave: texto, secreto: Caja.leer()) }
            } else {
                guard plazoValido else { throw Aviso("Indica una cantidad válida de días.") }
                ejecutar({ try Licencias.emitir(id, dias: n, secreto: Caja.leer()) }, genera: true)
            }
        } catch { avisar(error.localizedDescription, fallo: true) }
    }

    private var cabecera: some View {
        HStack(spacing: 10) {
            Image(systemName: "key.fill").font(.title2).foregroundColor(.black)
                .frame(width: 42, height: 42).background(oro, in: RoundedRectangle(cornerRadius: 13))
            (Text("JULIO ") + Text("KEY").foregroundColor(oro)).font(.title2.bold())
            Spacer()
            Button { codigo = ""; entrada = ""; periodo = 0; cantidad = "30"; limpiar(); foco = false } label: { Image(systemName: "trash").frame(width: 36, height: 44) }.accessibilityLabel("Limpiar")
            Menu {
                Button("Importar archivo privado") { importar = true }
                Button("Eliminar del iPhone", role: .destructive) { borrar = true }
            } label: { Image(systemName: "gearshape").frame(width: 36, height: 44) }
                .accessibilityLabel("Ajustes")
        }
    }
    private func campo(_ titulo: String, _ ejemplo: String, _ valor: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titulo).font(.headline)
            HStack {
                TextField(ejemplo, text: valor).font(.system(.body, design: .monospaced))
                    .textInputAutocapitalization(.characters).disableAutocorrection(true)
                    .keyboardType(.asciiCapable).focused($foco).accessibilityLabel(titulo)
                Button { if let texto = UIPasteboard.general.string { valor.wrappedValue = texto } } label: { Image(systemName: "doc.on.clipboard").frame(width: 40, height: 44) }
                    .accessibilityLabel("Pegar " + titulo)
            }.padding(.leading, 14).padding(.trailing, 4).padding(.vertical, 4)
                .background(panel, in: RoundedRectangle(cornerRadius: 13))
        }
    }
    private var vigencia: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Vigencia").font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)], spacing: 8) {
                ForEach(plazos, id: \.self) { n in
                    Button { periodo = n; foco = false } label: {
                        Text(n == 0 ? "Permanente" : n == -1 ? "Otra" : "\(n) días")
                            .font(.subheadline.weight(.medium)).frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundColor(periodo == n ? oro : .white)
                            .background(periodo == n ? oro.opacity(0.18) : panel, in: RoundedRectangle(cornerRadius: 12))
                    }.accessibilityAddTraits(periodo == n ? .isSelected : [])
                }
            }
            if periodo == -1 {
                HStack {
                    Text("Días")
                    TextField("Cantidad", text: $cantidad).keyboardType(.numberPad).focused($foco)
                        .padding(12).background(panel, in: RoundedRectangle(cornerRadius: 10))
                }
            }
            if dias > 0 && plazoValido {
                Text("Vence el \(Licencias.fecha(Licencias.hoy(Date()) + dias)) a las 00:00 UTC").font(.footnote).foregroundColor(oro)
            }
        }
    }
    private var resultado: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(comprobar ? "ESTADO" : "CLAVE DE ACTIVACIÓN").font(.caption.bold()).foregroundColor(oro)
            if !salida.isEmpty {
                Text(salida).font(.system(.title3, design: .monospaced).bold()).minimumScaleFactor(0.65).lineLimit(1)
                Button {
                    UIPasteboard.general.setItems([[UTType.plainText.identifier: salida]],
                        options: [.localOnly: true, .expirationDate: Date().addingTimeInterval(120)])
                    avisar("Clave copiada")
                } label: { Label("Copiar", systemImage: "doc.on.doc").frame(minHeight: 44) }
            } else if mensaje.isEmpty {
                Text(comprobar ? "Pendiente de verificación" : "•••• – •••• – •••• – ••••").foregroundColor(.secondary)
            }
            if !mensaje.isEmpty { Text(mensaje).foregroundColor(error ? .orange : .mint) }
        }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 16))
    }
    var body: some View {
        ZStack {
            fondo.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    cabecera
                    Picker("Acción", selection: $comprobar) {
                        Text("Generar").tag(false)
                        Text("Verificar").tag(true)
                    }.pickerStyle(.segmented)
                    campo("Código del dispositivo", "A1B2-C3D4", $codigo)
                    if comprobar { campo("Clave de activación", "XXXX-XXXX-XXXX-XXXX", $entrada) }
                    else { vigencia }
                    Button(action: accion) {
                        Label(comprobar ? "Verificar clave" : "Generar clave", systemImage: comprobar ? "checkmark.shield" : "key")
                            .font(.headline).foregroundColor(.black).frame(maxWidth: .infinity, minHeight: 52)
                            .background(oro, in: RoundedRectangle(cornerRadius: 14))
                    }
                    resultado
                }.padding(20).frame(maxWidth: 560).frame(maxWidth: .infinity)
            }.disabled(ocupado)
            if ocupado { ProgressView().padding().background(.regularMaterial, in: Capsule()) }
            if fase != .active { fondo.ignoresSafeArea() }
        }.tint(oro)
        .onChange(of: comprobar) { nuevo in
            if nuevo && !salida.isEmpty { entrada = salida }
            foco = false; limpiar()
        }
        .onChange(of: codigo) { _ in limpiar() }
        .onChange(of: entrada) { _ in limpiar() }
        .onChange(of: periodo) { _ in limpiar() }
        .onChange(of: cantidad) { _ in limpiar() }
        .toolbar { ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Listo") { foco = false } } }
        .fileImporter(isPresented: $importar, allowedContentTypes: [.data]) { respuesta in
            switch respuesta {
            case .success(let url): ejecutar { try Caja.importar(url); return "Archivo privado guardado en el llavero." }
            case .failure: avisar("No se pudo abrir el archivo.", fallo: true)
            }
        }
        .alert("¿Eliminar el archivo privado del llavero?", isPresented: $borrar) {
            Button("Cancelar", role: .cancel) {}
            Button("Eliminar", role: .destructive) { ejecutar { try Caja.eliminar(); return "Eliminado del llavero." } }
        } message: { Text("Conserva el original en tu PC para poder volver a importarlo.") }
    }
}
