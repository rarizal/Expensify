import SwiftUI
import UIKit // perlu untuk UIBezierPath

struct Bubble: View {
    var body: some View {
        ScrollView { // biar bisa scroll kalau teks panjang
            VStack(spacing: 0) {
                // Pesan milik kita (align kanan)
                HStack {

                    Text("Here’s to the crazy ones, the misfits, the rebels, the troublemakers, the round pegs in the square holes… the ones who see things differently — they’re not fond of rules…")
                        .padding(14)
                        .background(Color(UIColor.systemBlue))
                        .clipShape(BubbleShape(myMessage: true))
                        .foregroundColor(.white)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: 280, alignment: .trailing)
                    
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                
                    
                

                // Pesan lawan bicara (align kiri)
                HStack {
                    Text("You can quote them, disagree with them, glorify or vilify them, but the only thing you can’t do is ignore them because they change things…")
                        .padding(12)
                        .foregroundColor(.primary)
                        .background(Color.secondary.opacity(0.2))
                        .clipShape(BubbleShape(myMessage: false))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: 280, alignment: .leading)
                    Spacer(minLength: 0)
                }
                .padding(.trailing, 55)
                .padding(.vertical, 10)
            }
            .padding(.horizontal, 15)
        }
        .background(Color(UIColor.systemGroupedBackground))
    }
}

/// Bentuk balon chat, dengan ekor kiri/kanan sesuai myMessage
struct BubbleShape: Shape {
    var myMessage: Bool

    func path(in rect: CGRect) -> Path {
        let width = rect.width
        let height = rect.height

        let p = UIBezierPath()
        if !myMessage {
            // bubble kiri
            p.move(to: CGPoint(x: 20, y: height))
            p.addLine(to: CGPoint(x: width - 15, y: height))
            p.addCurve(to: CGPoint(x: width, y: height - 15),
                       controlPoint1: CGPoint(x: width - 8, y: height),
                       controlPoint2: CGPoint(x: width, y: height - 8))
            p.addLine(to: CGPoint(x: width, y: 15))
            p.addCurve(to: CGPoint(x: width - 15, y: 0),
                       controlPoint1: CGPoint(x: width, y: 8),
                       controlPoint2: CGPoint(x: width - 8, y: 0))
            p.addLine(to: CGPoint(x: 20, y: 0))
            p.addCurve(to: CGPoint(x: 5, y: 15),
                       controlPoint1: CGPoint(x: 12, y: 0),
                       controlPoint2: CGPoint(x: 5, y: 8))
            p.addLine(to: CGPoint(x: 5, y: height - 10))
            p.addCurve(to: CGPoint(x: 0, y: height),
                       controlPoint1: CGPoint(x: 5, y: height - 1),
                       controlPoint2: CGPoint(x: 0, y: height))
            p.addLine(to: CGPoint(x: -1, y: height))
            p.addCurve(to: CGPoint(x: 12, y: height - 4),
                       controlPoint1: CGPoint(x: 4, y: height + 1),
                       controlPoint2: CGPoint(x: 8, y: height - 1))
            p.addCurve(to: CGPoint(x: 20, y: height),
                       controlPoint1: CGPoint(x: 15, y: height),
                       controlPoint2: CGPoint(x: 20, y: height))
        } else {
            // bubble kanan
            p.move(to: CGPoint(x: width - 20, y: height))
            p.addLine(to: CGPoint(x: 15, y: height))
            p.addCurve(to: CGPoint(x: 0, y: height - 15),
                       controlPoint1: CGPoint(x: 8, y: height),
                       controlPoint2: CGPoint(x: 0, y: height - 8))
            p.addLine(to: CGPoint(x: 0, y: 15))
            p.addCurve(to: CGPoint(x: 15, y: 0),
                       controlPoint1: CGPoint(x: 0, y: 8),
                       controlPoint2: CGPoint(x: 8, y: 0))
            p.addLine(to: CGPoint(x: width - 20, y: 0))
            p.addCurve(to: CGPoint(x: width - 5, y: 15),
                       controlPoint1: CGPoint(x: width - 12, y: 0),
                       controlPoint2: CGPoint(x: width - 5, y: 8))
            p.addLine(to: CGPoint(x: width - 5, y: height - 12))
            p.addCurve(to: CGPoint(x: width, y: height),
                       controlPoint1: CGPoint(x: width - 5, y: height - 1),
                       controlPoint2: CGPoint(x: width, y: height))
            p.addLine(to: CGPoint(x: width + 1, y: height))
            p.addCurve(to: CGPoint(x: width - 12, y: height - 4),
                       controlPoint1: CGPoint(x: width - 4, y: height + 1),
                       controlPoint2: CGPoint(x: width - 8, y: height - 1))
            p.addCurve(to: CGPoint(x: width - 20, y: height),
                       controlPoint1: CGPoint(x: width - 15, y: height),
                       controlPoint2: CGPoint(x: width - 20, y: height))
        }
        return Path(p.cgPath)
    }
}

#Preview {
    Bubble()
}
