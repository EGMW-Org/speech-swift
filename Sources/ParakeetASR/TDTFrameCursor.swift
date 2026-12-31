/// Position of a TDT greedy decode on the encoder's frame axis.
///
/// The model predicts, with every step, how many frames to advance. This follows
/// NeMo's TDT rule: a token with duration 0 stays on its frame, because the next token
/// is predicted for that same frame. Moving on regardless skips that token; with runs of
/// digits it turned "10,000" into "1,000". A blank always advances at least one frame.
struct TDTFrameCursor: Equatable {
    /// Tokens allowed on one frame before the cursor must advance (NeMo `max_symbols`).
    static let defaultMaxSymbolsPerFrame = 10

    private(set) var frame = 0
    private var symbolsOnFrame = 0
    private let maxSymbolsPerFrame: Int

    init(maxSymbolsPerFrame: Int = Self.defaultMaxSymbolsPerFrame) {
        self.maxSymbolsPerFrame = max(maxSymbolsPerFrame, 1)
    }

    /// Advance past a blank by its predicted duration.
    mutating func advanceAfterBlank(duration: Int) {
        move(by: max(duration, 1))
    }

    /// Advance past an emitted token. Duration 0 keeps the frame until the per-frame limit.
    mutating func advanceAfterToken(duration: Int) {
        guard duration <= 0 else {
            move(by: duration)
            return
        }
        symbolsOnFrame += 1
        if symbolsOnFrame >= maxSymbolsPerFrame { move(by: 1) }
    }

    private mutating func move(by frames: Int) {
        frame += frames
        symbolsOnFrame = 0
    }
}
