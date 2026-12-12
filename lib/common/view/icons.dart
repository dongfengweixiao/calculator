import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../extensions/target_platform_x.dart';
import '../../settings/settings_service.dart';
import '../../settings/shared_preferences_keys.dart';

class Iconz {
  static int get _iconSetIndex {
    final stored = di<SettingsService>().getInt(SPKeys.iconSetIndex);
    if (stored != null && stored >= 0 && stored < IconSet.values.length) {
      return stored;
    }
    return IconSet.platformDefaultIndex;
  }

  static bool get cupertino => _iconSetIndex == IconSet.cupertino.index;

  static IconData get show =>
      cupertino ? CupertinoIcons.eye : Icons.remove_red_eye_outlined;

  static IconData get showLyrics =>
      cupertino ? CupertinoIcons.chat_bubble_text_fill : Icons.chat_bubble;

  static IconData get hideLyrics =>
      cupertino ? CupertinoIcons.chat_bubble_text : Icons.chat_bubble_outline;

  static IconData get hide =>
      cupertino ? CupertinoIcons.eye_slash : Icons.visibility_off_outlined;

  static IconData get dropdown =>
      cupertino ? CupertinoIcons.chevron_down : Icons.arrow_drop_down_rounded;

  static IconData get color =>
      cupertino ? CupertinoIcons.color_filter : Icons.color_lens_rounded;

  static IconData get home =>
      cupertino ? CupertinoIcons.home : Icons.home_outlined;
  static IconData get homeFilled =>
      cupertino ? CupertinoIcons.home : Icons.home_rounded;

  static IconData get image =>
      cupertino ? CupertinoIcons.photo : Icons.image_not_supported;

  static IconData get warning => cupertino
      ? CupertinoIcons.exclamationmark_triangle_fill
      : Icons.warning_rounded;

  static IconData get menu =>
      cupertino ? CupertinoIcons.bars : Icons.menu_rounded;

  static IconData get export =>
      cupertino ? CupertinoIcons.arrow_down : Icons.arrow_downward;

  static IconData get import =>
      cupertino ? CupertinoIcons.arrow_up : Icons.arrow_upward;

  static IconData get materialSidebar => Icons.menu_rounded;

  static IconData get sidebar =>
      cupertino ? CupertinoIcons.sidebar_left : materialSidebar;

  static IconData get updateAvailable => cupertino
      ? CupertinoIcons.arrow_up_circle
      : Icons.arrow_circle_up_rounded;

  static IconData get remove =>
      cupertino ? CupertinoIcons.trash : Icons.delete_outline_rounded;

  static IconData get check =>
      cupertino ? CupertinoIcons.check_mark : Icons.check_rounded;
  static IconData get musicNote =>
      cupertino ? CupertinoIcons.double_music_note : Icons.music_note_rounded;
  static IconData get artist =>
      cupertino ? CupertinoIcons.music_albums : Icons.interpreter_mode_outlined;
  static IconData get album =>
      cupertino ? CupertinoIcons.circle : Icons.album_rounded;
  static IconData get external =>
      cupertino ? CupertinoIcons.link : Icons.link_rounded;
  static IconData get starFilled =>
      cupertino ? CupertinoIcons.star_fill : Icons.star_rounded;
  static IconData get star =>
      cupertino ? CupertinoIcons.star : Icons.star_outline_rounded;
  static IconData get offline =>
      cupertino ? CupertinoIcons.wifi_slash : Icons.offline_bolt_rounded;
  static IconData get cloud =>
      cupertino ? CupertinoIcons.cloud : Icons.cloud_outlined;
  static IconData get pause =>
      cupertino ? CupertinoIcons.pause : Icons.pause_rounded;

  static IconData get playFilled =>
      cupertino ? CupertinoIcons.play_fill : Icons.play_arrow_rounded;
  static IconData get upload =>
      cupertino ? CupertinoIcons.up_arrow : Icons.download_outlined;
  static IconData get download =>
      cupertino ? CupertinoIcons.down_arrow : Icons.download_outlined;
  static IconData get downloadFilled =>
      cupertino ? CupertinoIcons.down_arrow : Icons.download_rounded;
  static IconData get podcast =>
      cupertino ? CupertinoIcons.mic : Icons.podcasts_outlined;
  static IconData get podcastFilled =>
      cupertino ? CupertinoIcons.mic_fill : Icons.podcasts_rounded;
  static IconData get radio => cupertino
      ? CupertinoIcons.antenna_radiowaves_left_right
      : Icons.radio_outlined;
  static IconData get radioFilled => cupertino
      ? CupertinoIcons.antenna_radiowaves_left_right
      : Icons.radio_rounded;

  static IconData get localAudio {
    if (cupertino) {
      if (isMobile) {
        return CupertinoIcons.device_phone_portrait;
      }
      return CupertinoIcons.device_laptop;
    }
    return isMobile ? Icons.phone_android_outlined : Icons.computer_rounded;
  }

  static IconData get localAudioFilled {
    if (cupertino) {
      if (isMobile) {
        return CupertinoIcons.device_phone_portrait;
      }
      return CupertinoIcons.device_laptop;
    }
    return isMobile ? Icons.phone_android_rounded : Icons.computer_rounded;
  }

  static IconData get copy =>
      cupertino ? CupertinoIcons.doc_on_clipboard : Icons.copy_rounded;

  static IconData get explore =>
      cupertino ? CupertinoIcons.compass : Icons.explore_rounded;

  static IconData get drag =>
      cupertino ? CupertinoIcons.move : Icons.drag_handle_rounded;

  static IconData get settings =>
      cupertino ? CupertinoIcons.settings : Icons.settings_outlined;

  static IconData get settingsFilled =>
      cupertino ? CupertinoIcons.settings : Icons.settings;

  static IconData get addToLibrary =>
      cupertino ? CupertinoIcons.plus : Icons.add;
  static IconData get removeFromLibrary =>
      cupertino ? CupertinoIcons.minus : Icons.remove;
  static IconData get refresh =>
      cupertino ? CupertinoIcons.refresh : Icons.refresh_rounded;
  static IconData get replay =>
      cupertino ? CupertinoIcons.arrow_counterclockwise_circle : Icons.undo;
  static IconData get speakerLowFilled =>
      cupertino ? CupertinoIcons.volume_off : Icons.volume_down_rounded;
  static IconData get speakerMediumFilled =>
      cupertino ? CupertinoIcons.volume_down : Icons.volume_down_rounded;
  static IconData get speakerHighFilled =>
      cupertino ? CupertinoIcons.volume_up : Icons.volume_up_rounded;
  static IconData get speakerMutedFilled =>
      cupertino ? CupertinoIcons.volume_off : Icons.volume_off_rounded;
  static IconData get fullWindowExit =>
      cupertino ? CupertinoIcons.arrow_down : Icons.arrow_downward_rounded;
  static IconData get fullWindow =>
      cupertino ? CupertinoIcons.arrow_up : Icons.arrow_upward_rounded;
  static IconData get fullScreenExit =>
      cupertino ? CupertinoIcons.fullscreen_exit : Icons.fullscreen_exit_rounded;
  static IconData get fullScreen =>
      cupertino ? CupertinoIcons.fullscreen : Icons.fullscreen_rounded;
  static IconData get repeatSingle =>
      cupertino ? CupertinoIcons.repeat_1 : Icons.repeat_one_rounded;
  static IconData get shuffle =>
      cupertino ? CupertinoIcons.shuffle : Icons.shuffle_rounded;
  static IconData get levelMiddle =>
      cupertino ? CupertinoIcons.speedometer : Icons.speed_rounded;
  static IconData get levelHigh =>
      cupertino ? CupertinoIcons.speedometer : Icons.speed_rounded;
  static IconData get levelLow =>
      cupertino ? CupertinoIcons.speedometer : Icons.speed_rounded;
  static IconData get skipBackward =>
      cupertino ? CupertinoIcons.backward_end : Icons.skip_previous_rounded;
  static IconData get skipForward =>
      cupertino ? CupertinoIcons.forward_end : Icons.skip_next_rounded;
  static IconData get goBack =>
      cupertino ? CupertinoIcons.back : Icons.arrow_back_rounded;
  static IconData get goNext =>
      cupertino ? CupertinoIcons.forward : Icons.arrow_forward_rounded;
  static IconData get forward30 =>
      cupertino ? CupertinoIcons.goforward_30 : Icons.forward_30_rounded;
  static IconData get backward10 =>
      cupertino ? CupertinoIcons.gobackward_10 : Icons.replay_10_rounded;
  static IconData get goUp =>
      cupertino ? CupertinoIcons.up_arrow : Icons.arrow_upward_rounded;
  static IconData get share => cupertino ? CupertinoIcons.share : Icons.share;
  static IconData get startPlayList =>
      cupertino ? CupertinoIcons.play_circle : Icons.playlist_play_rounded;
  static IconData get playlist =>
      cupertino ? CupertinoIcons.music_note_list : Icons.list_rounded;
  static IconData get pen => cupertino ? CupertinoIcons.pen : Icons.edit_rounded;
  static IconData get pin =>
      cupertino ? CupertinoIcons.pin : Icons.push_pin_outlined;
  static IconData get pinFilled =>
      cupertino ? CupertinoIcons.pin_fill : Icons.push_pin_rounded;
  static IconData get heart =>
      cupertino ? CupertinoIcons.heart : Icons.favorite_outline_rounded;
  static IconData get heartFilled =>
      cupertino ? CupertinoIcons.heart_fill : Icons.favorite_rounded;
  static IconData get globe =>
      cupertino ? CupertinoIcons.globe : Icons.language;
  static IconData get imageMissing => cupertino
      ? CupertinoIcons.question_diamond
      : Icons.image_not_supported_outlined;
  static IconData get imageMissingFilled => cupertino
      ? CupertinoIcons.question_diamond_fill
      : Icons.image_not_supported_rounded;
  static IconData get plus => cupertino ? CupertinoIcons.plus : Icons.add_rounded;
  static IconData get search =>
      cupertino ? CupertinoIcons.search : Icons.search_rounded;
  IconData? get clear => cupertino ? CupertinoIcons.clear : Icons.clear_rounded;
  static IconData get viewMore =>
      cupertino ? CupertinoIcons.ellipsis_vertical : Icons.more_vert_rounded;
  static IconData get close =>
      cupertino ? CupertinoIcons.clear : Icons.clear_rounded;
  static IconData get list =>
      cupertino ? CupertinoIcons.list_bullet : Icons.list_rounded;
  static IconData get grid =>
      cupertino ? CupertinoIcons.square_grid_3x2_fill : Icons.grid_on_rounded;
  static IconData get move =>
      cupertino ? CupertinoIcons.move : Icons.move_down_rounded;
  static IconData get materialAscending => Icons.sort_rounded;
  static IconData get ascending =>
      cupertino ? CupertinoIcons.sort_up : materialAscending;
  static IconData get descending =>
      cupertino ? CupertinoIcons.sort_down : Icons.sort_rounded;
  static IconData get info => cupertino ? CupertinoIcons.info : Icons.info_rounded;
  static IconData get clearAll =>
      cupertino ? CupertinoIcons.paintbrush : Icons.cleaning_services_rounded;

  static IconData get insertIntoQueue =>
      cupertino ? CupertinoIcons.play_circle : Icons.playlist_add;
  static IconData get sleep =>
      cupertino ? CupertinoIcons.moon : Icons.mode_night_rounded;
  static IconData get markAllRead =>
      cupertino ? CupertinoIcons.check_mark_circled_solid : Icons.check_circle;
  static IconData get radioHistory =>
      cupertino ? CupertinoIcons.clock : Icons.history_rounded;
}

enum IconSet {
  cupertino,
  material;

  static int get platformDefaultIndex {
    if (isMacOS || isIOS) return cupertino.index;
    return material.index;
  }
}
