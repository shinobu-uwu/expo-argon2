import ExpoModulesCore
import Argon2Swift

public class ExpoArgon2Module: Module {
    public func definition() -> ModuleDefinition {
        Name("ExpoArgon2")
        Function("hash", self.hash)
        AsyncFunction("hashAsync", self.hash)
    }
  
    /// Reads a numeric option.
    ///
    /// JavaScript numbers arrive through the bridge as `Double`, so
    /// `options[key] as? Int` returns nil and the default is used instead of
    /// the caller's value. This accepts any numeric representation, matching
    /// what the Android implementation already does with
    /// `(options[key] as? Number)?.toInt()`.
    private func intOption(_ options: [String: Any], _ key: String, _ fallback: Int) -> Int {
        if let number = options[key] as? NSNumber { return number.intValue }
        if let double = options[key] as? Double { return Int(double) }
        if let int = options[key] as? Int { return int }
        return fallback
    }

    private func hash(password: Data, salt: Data, options: [String: Any]) throws -> [String: Any] {
        let timeCost = intOption(options, "timeCost", 3)
        let memoryCost = intOption(options, "memoryCost", 4096)
        let parallelism = intOption(options, "parallelism", 1)
        let hashLength = intOption(options, "hashLength", 32)
        let typeString = options["type"] as? String ?? "argon2id"
        let type: Argon2Type

        switch (typeString) {
          case "argon2d":
            type = .d
          case "argon2i":
            type = .i
          case "argon2id":
            type = .id
          default:
            throw Exception(name: "InvalidMode", description: "Invalid Argon2 mode: \(typeString)")
        }

        let result = try Argon2Swift.hashPasswordBytes(password: password, salt: Salt.init(bytes: salt), iterations: timeCost, memory: memoryCost, parallelism: parallelism, length: hashLength, type: type)

        return [
          "hex": result.hexString(),
          "raw": result.hashData(),
          // i'm not sure why, but the encoded string has trailing null characters that need to be trimmed
          "encoded": result.encodedString().trimmingCharacters(in: CharacterSet(charactersIn: "\0"))
        ]
    }
}
