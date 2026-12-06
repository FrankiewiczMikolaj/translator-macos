import Foundation

/// Wire types for the OpenAI Chat Completions API, limited to the fields the app uses.
enum ChatCompletionsAPI {
    struct Message: Encodable, Equatable {
        enum Role: String, Encodable {
            case system
            case user
        }

        let role: Role
        let content: String
    }

    struct Request: Encodable {
        let model: String
        let messages: [Message]
        var stream = true
    }

    /// One server-sent event of a streamed completion.
    struct Chunk: Decodable {
        struct Choice: Decodable {
            struct Delta: Decodable {
                let content: String?
            }

            let delta: Delta?
        }

        let choices: [Choice]?
        let error: APIError?

        var content: String? { choices?.first?.delta?.content }
    }

    struct APIError: Decodable, Equatable {
        let message: String?
        let code: Int?

        private enum CodingKeys: String, CodingKey {
            case message
            case code
        }

        init(message: String?, code: Int?) {
            self.message = message
            self.code = code
        }

        /// Providers send the code as a number or a string.
        init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            message = try container.decodeIfPresent(String.self, forKey: .message)
            if let number = try? container.decodeIfPresent(Int.self, forKey: .code) {
                code = number
            } else {
                code = (try? container.decodeIfPresent(String.self, forKey: .code)).flatMap { Int($0) }
            }
        }
    }

    /// Error body of a failed request: `{"error": {"message": …}}` or `{"message": …}`.
    struct ErrorResponse: Decodable {
        let error: APIError?
        let message: String?

        var bestMessage: String? { error?.message ?? message }
    }

    struct ModelList: Decodable {
        struct Model: Decodable {
            let id: String
        }

        let data: [Model]
    }
}

// MARK: - Streaming

extension ChatCompletionsAPI {
    enum StreamEvent: Equatable {
        case content(String)
        case failure(APIError)
        case done
    }

    /// Parses one line of a server-sent event stream. Returns `nil` for lines that carry no
    /// event: comments, keep-alives, empty deltas, and unparsable payloads.
    static func parseStreamLine(_ line: String) -> StreamEvent? {
        guard line.hasPrefix("data:") else { return nil }
        let payload = line.dropFirst("data:".count).trimmingCharacters(in: .whitespaces)
        if payload == "[DONE]" { return .done }

        guard let chunk = try? JSONDecoder().decode(Chunk.self, from: Data(payload.utf8)) else { return nil }
        if let error = chunk.error { return .failure(error) }
        if let content = chunk.content, !content.isEmpty { return .content(content) }
        return nil
    }

    /// A readable message from an error response body.
    static func errorMessage(from body: Data) -> String {
        if let response = try? JSONDecoder().decode(ErrorResponse.self, from: body), let message = response.bestMessage {
            return message
        }
        return String(decoding: body.prefix(200), as: UTF8.self)
    }
}
