//
//  TestView.swift
//  Genidraw
//
//  Created by Gilberto Neto on 04/02/25.
//

import SwiftUI
import PencilKit
import Vision
import CoreML

let funnyResponses = [
    "Não faço ideia, mas parece um pato com sono! 🦆",
    "Talvez um cachorro... ou uma nuvem? ☁️",
    "Isso é arte abstrata? 🎨",
    "Parece um alienígena perdido! 👽"
]

struct DrawingView: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.isOpaque = false
        canvasView.backgroundColor = .clear
        canvasView.drawingPolicy = .anyInput
        canvasView.tool = PKInkingTool(.pen, color: .oneBlue, width: 5)
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
}

struct HomeView: View {
    @State private var canvasView = PKCanvasView()
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var brushColor: Color = .black
    
    var body: some View {
        NavigationStack {
            VStack {
                ZStack {
                    DrawingView(canvasView: $canvasView)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(.white))
                        .cornerRadius(17)
                        .padding()
                    Image("GenidrawLogo2")
                        .resizable()
                        .opacity(0.02)
                        .frame(width: 537.9, height: 143.2)
                        .scaledToFit()
                        .padding()
                }
                HStack {
                    Button(action: {
                        canvasView.drawing = PKDrawing()
                    }, label: {
                        ZStack {
                            Circle()
                                .frame(width: 50, height: 50)
                                .foregroundStyle(.oneRed)
                            Circle()
                                .frame(width: 42, height: 42)
                                .foregroundStyle(.twoBlue)
                            Image(systemName: "eraser.fill")
                                .resizable()
                                .frame(width: 23, height: 23)
                                .foregroundStyle(.white)
                        }
                    })
                    Spacer().frame(width: 20)
                    Button(action: {
                        recognizeDrawing()
                    }, label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 100)
                                .frame(width: 158, height: 50)
                                .foregroundStyle(LinearGradient(gradient: Gradient(colors: [Color.twoBlue, Color.threeBlue]), startPoint: .leading, endPoint: .trailing))
                            HStack(spacing: 10) {
                                Text("Identificar")
                                    .fontWeight(.semibold)
                                    .font(.system(size: 20))
                                    .foregroundStyle(Color.white)
                                Image(systemName: "wand.and.sparkles")
                                    .resizable()
                                    .frame(width: 25, height: 25)
                                    .foregroundStyle(Color.white)
                            }
                        }
                    })
//                    .padding()
//                    .background(Color.blue.opacity(0.7))
//                    .foregroundColor(.white)
//                    .cornerRadius(100)
                    .alert(isPresented: $showAlert) {
                        Alert(title: Text("Resultado"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
                    }
                }
                .padding(.bottom, 20)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { }) {
                        Image(systemName: "info.circle")
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.white)
                    }
                }
            }
            .background(Color.oneBlue)
        }
    }
    func recognizeDrawing() {
        guard let image = getImageFromCanvas(),
              let cgImage = image.cgImage else {
            print("Erro ao capturar imagem do desenho.")
            alertMessage = "Erro ao capturar desenho."
            showAlert = true
            return
        }

        do {
            // Carregar o modelo de ML
            let model = try VNCoreMLModel(for: MyImageClassifier_1().model)
            let request = VNCoreMLRequest(model: model) { request, error in
                guard let results = request.results as? [VNClassificationObservation], let bestResult = results.first else {
                    let randomResponse = funnyResponses.randomElement() ?? "Hmmm... tente de novo! 🤔"
                    DispatchQueue.main.async {
                        alertMessage = randomResponse
                        showAlert = true
                    }
                    return
                }

                DispatchQueue.main.async {
                    alertMessage = "Parece um(a) \(bestResult.identifier) com \(Int(bestResult.confidence * 100))% de certeza."
                    showAlert = true
                }
            }

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try handler.perform([request])
                } catch {
                    DispatchQueue.main.async {
                        alertMessage = "Erro ao processar imagem."
                        showAlert = true
                    }
                    print("Erro ao processar imagem: \(error.localizedDescription)")
                }
            }

        } catch {
            print("Erro ao carregar modelo: \(error.localizedDescription)")
        }
    }
    func getImageFromCanvas() -> UIImage? {
        let imageRenderer = UIGraphicsImageRenderer(size: canvasView.bounds.size)
        return imageRenderer.image { _ in
            canvasView.drawHierarchy(in: canvasView.bounds, afterScreenUpdates: true)
        }
    }
}

#Preview {
    HomeView()
}
