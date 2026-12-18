//
//  MediaStatusExtensions.swift
//  google_cast
//
//  Created by LUIZ FELIPE ALVES LIMA on 28/06/22.
//

import Foundation
import GoogleCast

extension GCKMediaStatus {
    private var supportedMediaCommandsMask: Int {
        let commands = [
            kGCKMediaCommandPause,
            kGCKMediaCommandSeek,
            kGCKMediaCommandSetVolume,
            kGCKMediaCommandToggleMute,
            kGCKMediaCommandSkipForward,
            kGCKMediaCommandSkipBackward,
            kGCKMediaCommandQueueNext,
            kGCKMediaCommandQueuePrevious,
            kGCKMediaCommandQueueShuffle,
            kGCKMediaCommandSkipAd,
            kGCKMediaCommandQueueRepeatAll,
            kGCKMediaCommandQueueRepeatOne,
            kGCKMediaCommandQueueRepeat,
            kGCKMediaCommandEditTracks,
            kGCKMediaCommandSetPlaybackRate,
            kGCKMediaCommandLike,
            kGCKMediaCommandDislike,
            kGCKMediaCommandFollow,
            kGCKMediaCommandUnfollow,
            kGCKMediaCommandStreamTransfer,
        ]

        return commands.reduce(0) { mask, command in
            isMediaCommandSupported(command) ? mask | command : mask
        }
    }
    
    func toMap() -> Dictionary<String, Any> {
    
        var dict = Dictionary<String, Any>()
        dict["mediaSessionID"] = self.mediaSessionID
        dict["playerState"] = self.playerState.rawValue
        dict["playingAd"] = self.playingAd
        dict["idleReason"] = self.idleReason.rawValue
        dict["playbackRate"] = self.playbackRate
        dict["mediaInformation"] = self.mediaInformation?.toMap()
        dict["repeatMode"] = self.queueRepeatMode.rawValue
        dict["activeTrackIds"] = self.activeTrackIDs
        dict["queueHasNextItem"] = self.queueHasNextItem
        dict["queueHasPreviousItem"] =  self.queueHasPreviousItem
        dict["currentItemId"] = self.currentItemID
        dict["volume"] = self.volume
        dict["isMuted"] = self.isMuted
        dict["supportedMediaCommands"] = self.supportedMediaCommandsMask
        if let customData = self.customData {
            dict["customData"] = customData
        }

        // Live seekable range
        if let liveSeekableRange = self.liveSeekableRange {
            dict["liveSeekableRange"] = [
                "start": Int(liveSeekableRange.startTime),
                "end": Int(liveSeekableRange.endTime),
                "isMovingWindow": liveSeekableRange.isMovingWindow,
                "isLiveDone": liveSeekableRange.isLiveDone
            ]
        }

        // Add stream position if available, though it's usually retrieved separately
        // dict["streamPosition"] = self.streamPosition

        return dict
    }
    
    
    
}
