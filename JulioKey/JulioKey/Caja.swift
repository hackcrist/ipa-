import Foundation
import Security

enum Caja {
    static var consulta: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: Bundle.main.bundleIdentifier ?? "JulioKey",
         kSecAttrAccount as String: "licencias"]
    }
    static func importar(_ url: URL) throws {
        let permiso = url.startAccessingSecurityScopedResource()
        defer { if permiso { url.stopAccessingSecurityScopedResource() } }
        let archivo = try FileHandle(forReadingFrom: url)
        defer { try? archivo.close() }
        guard let datos = try archivo.read(upToCount: 33), datos.count == 32 else {
            throw Aviso("El archivo de JULIO KEY debe tener 32 bytes.")
        }
        guard let bloqueo = SecAccessControlCreateWithFlags(nil, kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
                                                           .userPresence, nil) else {
            throw Aviso("Activa el código de desbloqueo del iPhone.")
        }
        var item = consulta
        item[kSecAttrAccessControl as String] = bloqueo
        item[kSecValueData as String] = datos
        let estado = SecItemAdd(item as CFDictionary, nil)
        if estado == errSecDuplicateItem { throw Aviso("Ya hay un archivo privado. Elimínalo antes de cambiarlo.") }
        guard estado == errSecSuccess else { throw Aviso("No se pudo guardar. Revisa el código de desbloqueo del iPhone.") }
    }
    static func leer() throws -> Data {
        var item = consulta
        item[kSecReturnData as String] = true
        item[kSecUseOperationPrompt as String] = "Autoriza el uso de JULIO KEY"
        var ref: CFTypeRef?
        let estado = SecItemCopyMatching(item as CFDictionary, &ref)
        if estado == errSecItemNotFound { throw Aviso("Importa activation-secret.key desde el botón de ajustes.") }
        guard estado == errSecSuccess, let datos = ref as? Data else { throw Aviso("No se autorizó el acceso.") }
        return datos
    }
    static func eliminar() throws {
        _ = try leer()
        guard SecItemDelete(consulta as CFDictionary) == errSecSuccess else { throw Aviso("No se pudo eliminar.") }
    }
}
