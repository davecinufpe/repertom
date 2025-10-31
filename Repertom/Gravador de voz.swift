//
//  Gravador de voz.swift
//  Repertom
//
//  Created by Deivson Pereira da Silva on 29/10/25.
//
import Foundation

protocol AudioProcessorProtocol {
  func processAndSaveAudio(inputFileURL: URL, outputFileURL: URL) throws
    
}

import AVFoundation

class AudioProcessor:AudioProcessorProtocol {
  private var audioEngine: AVAudioEngine
  private var audioPlayerNode: AVAudioPlayerNode
  private var audioEQ: AVAudioUnitEQ
  private var audioFile: AVAudioFile?
  private var outputFile: AVAudioFile?
  init() {
    audioEngine = AVAudioEngine()
    audioPlayerNode = AVAudioPlayerNode()
    audioEQ = AVAudioUnitEQ(numberOfBands: 2)
    setFilters(audioEngine: audioEngine, audioEQ: audioEQ, audioPlayerNode: audioPlayerNode)
    audioEngine.connect(audioPlayerNode, to: audioEQ, format: nil)
    audioEngine.connect(audioEQ, to: audioEngine.mainMixerNode, format: nil)
  }
  func setFilters(audioEngine: AVAudioEngine, audioEQ: AVAudioUnitEQ, audioPlayerNode: AVAudioPlayerNode) {
    let band1 = audioEQ.bands[0]
    band1.filterType = .lowPass
    band1.frequency = 8000.0
    band1.bandwidth = 0.5
    band1.bypass = false
    let band2 = audioEQ.bands[1]
    band2.filterType = .highPass
    band2.frequency = 100.0
    band2.bandwidth = 0.5
    band2.bypass = false
    audioEngine.attach(audioPlayerNode)
    audioEngine.attach(audioEQ)
  }
  func processAndSaveAudio(inputFileURL: URL, outputFileURL: URL) throws {
    do {
      audioFile = try AVAudioFile(forReading: inputFileURL)
      var recordError:Bool = false
      let outputFormat = audioEngine.mainMixerNode.outputFormat(forBus: 0)
      outputFile = try AVAudioFile(forWriting: outputFileURL, settings: outputFormat.settings)
      audioEngine.mainMixerNode.installTap(onBus: 0, bufferSize: 4096, format: outputFormat) { buffer, _ in
        do {
          try self.outputFile?.write(from: buffer)
        } catch {
          recordError = true
        }
      }
      if recordError {
        throw AudioProcessError.recordError
      }
      try audioEngine.start()
      audioPlayerNode.scheduleFile(audioFile!, at: nil) {
        self.audioEngine.mainMixerNode.removeTap(onBus: 0)
      }
      audioPlayerNode.play()
    } catch {
      throw AudioProcessError.processError
    }
  }
}
enum AudioProcessError:Error{
  case recordError
  case processError
  case engineError(String)
}
