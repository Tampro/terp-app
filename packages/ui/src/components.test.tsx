import { act, fireEvent, render, renderHook, screen } from '@testing-library/react-native';
import { Text } from 'react-native';

import { Button, EmptyView, ErrorView, TextField, useAsyncPress } from './components';
import { ThemeProvider, useTheme } from './theme-provider';

function Probe() {
  const t = useTheme();
  return <Text testID="probe">{`${t.mode} ${t.colors.primary}`}</Text>;
}

describe('ThemeProvider', () => {
  it('applies the brand colour and brand mode', async () => {
    await render(
      <ThemeProvider brand={{ themeColor: 'green', themeMode: 'DARK' }}>
        <Probe />
      </ThemeProvider>,
    );
    expect(screen.getByTestId('probe')).toHaveTextContent('dark #10b981');
  });

  it("the user's own mode wins over the brand", async () => {
    await render(
      <ThemeProvider brand={{ themeColor: '#123456', themeMode: 'DARK' }} mode="light">
        <Probe />
      </ThemeProvider>,
    );
    expect(screen.getByTestId('probe')).toHaveTextContent('light #123456');
  });
});

describe('Button', () => {
  // fireEvent (RNTL 14) awaits the handler's promise inside act, so a held-open promise is tested on the hook.
  it('useAsyncPress: ignores presses while the first one is pending, then works again', async () => {
    let finish: () => void = () => {};
    const onPress = jest.fn(() => new Promise<void>((r) => (finish = r)));
    const { result } = await renderHook(() => useAsyncPress(onPress));

    let first: Promise<void> = Promise.resolve();
    await act(async () => {
      first = result.current.press();
    });
    expect(result.current.pending).toBe(true);
    await act(async () => {
      await result.current.press();
    });
    expect(onPress).toHaveBeenCalledTimes(1);

    await act(async () => {
      finish();
      await first;
    });
    expect(result.current.pending).toBe(false);
    let third: Promise<void> = Promise.resolve();
    await act(async () => {
      third = result.current.press(); // a new pending promise: don't await it inside act
    });
    expect(onPress).toHaveBeenCalledTimes(2);
    await act(async () => {
      finish();
      await third;
    });
  });

  it('shows a spinner and is disabled while loading', async () => {
    await render(<Button testID="b" title="Lưu" loading />);
    expect(screen.getByTestId('b')).toBeDisabled();
    expect(screen.queryByText('Lưu')).toBeNull();
  });

  it('resets after a rejected onPress (the caller shows the error)', async () => {
    const onPress = jest.fn().mockRejectedValue(new Error('x'));
    await render(<Button testID="b" title="Lưu" onPress={onPress} />);
    await fireEvent.press(screen.getByTestId('b'));
    expect(screen.getByTestId('b')).toBeEnabled();
    expect(screen.getByText('Lưu')).toBeOnTheScreen();
  });

  it('disabled: no press, stays visible', async () => {
    const onPress = jest.fn();
    await render(<Button testID="b" title="Lưu" onPress={onPress} disabled />);
    await fireEvent.press(screen.getByTestId('b'));
    expect(onPress).not.toHaveBeenCalled();
    expect(screen.getByTestId('b')).toBeDisabled();
  });
});

describe('TextField', () => {
  it('shows the label and the error under the field (testID-error)', async () => {
    await render(<TextField testID="f" label="Email" error="Email không hợp lệ" />);
    expect(screen.getByText('Email')).toBeOnTheScreen();
    expect(screen.getByTestId('f-error')).toHaveTextContent('Email không hợp lệ');
  });

  it('passes text changes through', async () => {
    const onChangeText = jest.fn();
    await render(<TextField testID="f" onChangeText={onChangeText} />);
    await fireEvent.changeText(screen.getByTestId('f'), 'abc');
    expect(onChangeText).toHaveBeenCalledWith('abc');
  });
});

describe('states', () => {
  it('EmptyView and ErrorView with retry', async () => {
    const retry = jest.fn();
    await render(
      <>
        <EmptyView title="Chưa có dữ liệu" />
        <ErrorView message="Mất kết nối" onRetry={retry} retryLabel="Thử lại" />
      </>,
    );
    expect(screen.getByTestId('state-empty')).toHaveTextContent('Chưa có dữ liệu');
    expect(screen.getByTestId('state-error')).toHaveTextContent(/Mất kết nối/);
    await fireEvent.press(screen.getByTestId('state-error-retry'));
    expect(retry).toHaveBeenCalledTimes(1);
  });
});
