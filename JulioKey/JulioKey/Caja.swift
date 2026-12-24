import Foundation

enum Caja {
    // Secreto compartido con JULIO VIP (el mismo de activation-secret.key).
    // Va incrustado en la app para uso personal: no hace falta importar nada.
    private static let incrustado = Data(base64Encoded: "dZiA3oGMP3nVf0Iw2e1PQfDVXQkmZQWUzFxxAjZhoP8=")!

    static func leer() throws -> Data {
        guard incrustado.count == 32 else { throw Aviso("Secreto incrustado incorrecto.") }
        return incrustado
    }
}
